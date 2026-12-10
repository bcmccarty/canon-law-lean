#!/usr/bin/env python3
"""
Render paper/main.tex + paper/references.bib into a standalone, LaTeX-typeset
academic HTML manuscript (docs/paper.html) and, with --pdf, compile a crisp
printable PDF (docs/paper.pdf) via headless Google Chrome / Chromium.

Zero external Python dependencies (pure Python 3 standard library).
"""

from __future__ import annotations

import argparse
import html
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path
from typing import Dict, List, Optional, Tuple


REPO_ROOT = Path(__file__).resolve().parent.parent
DEFAULT_TEX = REPO_ROOT / "paper" / "main.tex"
DEFAULT_BIB = REPO_ROOT / "paper" / "references.bib"
DEFAULT_HTML = REPO_ROOT / "docs" / "paper.html"
DEFAULT_PDF = REPO_ROOT / "docs" / "paper.pdf"


# ---------------------------------------------------------------------------
# Balanced-brace helpers & LaTeX accent decoding
# ---------------------------------------------------------------------------

ACCENT_MAP: Dict[Tuple[str, str], str] = {
    ("'", "a"): "á", ("'", "e"): "é", ("'", "i"): "í", ("'", "o"): "ó", ("'", "u"): "ú",
    ("'", "A"): "Á", ("'", "E"): "É", ("'", "I"): "Í", ("'", "O"): "Ó", ("'", "U"): "Ú",
    ("`", "a"): "à", ("`", "e"): "è", ("`", "i"): "ì", ("`", "o"): "ò", ("`", "u"): "ù",
    ('"', "a"): "ä", ('"', "e"): "ë", ('"', "i"): "ï", ('"', "o"): "ö", ('"', "u"): "ü",
    ('"', "A"): "Ä", ('"', "O"): "Ö", ('"', "U"): "Ü",
    ("^", "a"): "â", ("^", "e"): "ê", ("^", "i"): "î", ("^", "o"): "ô", ("^", "u"): "û",
    ("~", "n"): "ñ", ("~", "a"): "ã", ("~", "o"): "õ",
    ("c", "c"): "ç", ("c", "C"): "Ç",
}


def decode_latex_accents(s: str) -> str:
    def repl_braced(m: re.Match[str]) -> str:
        cmd, ch = m.group(1), m.group(2)
        return ACCENT_MAP.get((cmd, ch), ch)

    s = re.sub(r"\{\\(['\"`^~])\{?([A-Za-z])\}?\}", repl_braced, s)
    s = re.sub(r"\\(['\"`^~])\{([A-Za-z])\}", repl_braced, s)
    s = re.sub(r"\\c\{([A-Za-z])\}", lambda m: ACCENT_MAP.get(("c", m.group(1)), m.group(1)), s)
    for pat, uni in [
        (r"\{\\o\}", "ø"),
        (r"\{\\O\}", "Ø"),
        (r"\{\\aa\}", "å"),
        (r"\{\\AA\}", "Å"),
        (r"\{\\l\}", "ł"),
        (r"\{\\L\}", "Ł"),
        (r"\{\\ae\}", "æ"),
        (r"\{\\oe\}", "œ"),
        (r"\{\\ss\}", "ß"),
        (r"\\o(?![A-Za-z])(?:\{\})?", "ø"),
        (r"\\O(?![A-Za-z])(?:\{\})?", "Ø"),
        (r"\\ae(?![A-Za-z])(?:\{\})?", "æ"),
        (r"\\oe(?![A-Za-z])(?:\{\})?", "œ"),
        (r"\\ss(?![A-Za-z])(?:\{\})?", "ß"),
    ]:
        s = re.sub(pat, uni, s)
    return s


def read_balanced(text: str, pos: int, open_ch: str = "{", close_ch: str = "}") -> Tuple[str, int]:
    """Read balanced delimiter group starting at text[pos] == open_ch."""
    if pos >= len(text) or text[pos] != open_ch:
        raise ValueError(f"Expected '{open_ch}' at index {pos}")
    depth = 0
    start = pos + 1
    i = pos
    while i < len(text):
        ch = text[i]
        if ch == "\\" and i + 1 < len(text):
            i += 2
            continue
        if ch == open_ch:
            depth += 1
        elif ch == close_ch:
            depth -= 1
            if depth == 0:
                return text[start:i], i + 1
        i += 1
    raise ValueError(f"Unclosed '{open_ch}' starting at index {pos}")


def strip_tex_comments(tex: str) -> str:
    """Strip unescaped % line comments outside lstlisting environments."""
    parts = re.split(r"(\\begin\{lstlisting\}.*?\\end\{lstlisting\})", tex, flags=re.S)
    out: List[str] = []
    for idx, part in enumerate(parts):
        if idx % 2 == 1:
            out.append(part)
            continue
        lines = []
        for line in part.splitlines():
            i = 0
            cut = len(line)
            while i < len(line):
                if line[i] == "\\" and i + 1 < len(line):
                    i += 2
                    continue
                if line[i] == "%":
                    cut = i
                    break
                i += 1
            lines.append(line[:cut])
        out.append("\n".join(lines))
    return "".join(out)


# ---------------------------------------------------------------------------
# BibTeX parser
# ---------------------------------------------------------------------------

def parse_bib(bib_text: str) -> Dict[str, Dict[str, str]]:
    entries: Dict[str, Dict[str, str]] = {}
    i = 0
    n = len(bib_text)
    while i < n:
        m = re.search(r"@([A-Za-z]+)\s*\{", bib_text[i:])
        if not m:
            break
        entry_type = m.group(1).lower()
        body_start = i + m.end() - 1
        try:
            body, next_i = read_balanced(bib_text, body_start, "{", "}")
        except ValueError:
            break
        i = next_i
        if entry_type in {"comment", "preamble", "string"}:
            continue
        comma = body.find(",")
        if comma == -1:
            continue
        key = body[:comma].strip()
        rest = body[comma + 1 :]
        fields: Dict[str, str] = {"_type": entry_type, "_key": key}
        j = 0
        m_len = len(rest)
        while j < m_len:
            while j < m_len and rest[j] in " \t\r\n,":
                j += 1
            if j >= m_len:
                break
            fm = re.match(r"([A-Za-z0-9_-]+)\s*=\s*", rest[j:])
            if not fm:
                break
            fname = fm.group(1).lower()
            j += fm.end()
            if j < m_len and rest[j] == "{":
                val, j = read_balanced(rest, j, "{", "}")
            elif j < m_len and rest[j] == '"':
                j += 1
                vstart = j
                while j < m_len and rest[j] != '"':
                    if rest[j] == "\\" and j + 1 < m_len:
                        j += 2
                    else:
                        j += 1
                val = rest[vstart:j]
                j += 1
            else:
                vm = re.match(r"[^,\r\n]+", rest[j:])
                val = vm.group(0).strip() if vm else ""
                j += len(vm.group(0)) if vm else 1
            fields[fname] = re.sub(r"\s+", " ", val.strip())
        entries[key] = fields
    return entries


def clean_bib_value(val: str) -> str:
    val = decode_latex_accents(val)
    # Render \url{...} before stripping inner protective braces
    urls: List[str] = []

    def stash_url(m: re.Match[str]) -> str:
        u = m.group(1).strip()
        idx = len(urls)
        urls.append(f'<a href="{html.escape(u, quote=True)}" class="url">{html.escape(u)}</a>')
        return f"@@URL{idx}@@"

    val = re.sub(r"\\url\{([^}]+)\}", stash_url, val)
    val = re.sub(r"\\emph\{([^}]+)\}", lambda m: f"@@EM_OPEN@@{m.group(1)}@@EM_CLOSE@@", val)
    val = re.sub(r"\\S(?:\{\}| )?", lambda m: "§\u00a0" if m.group(0).endswith(" ") else "§", val)
    val = val.replace("{", "").replace("}", "")
    val = val.replace("---", "—").replace("--", "–").replace("~", "\u00a0")
    val = val.replace(r"\ ", " ").replace(r"\&", "&").replace(r"\%", "%").replace(r"\_", "_").replace(r"\$", "$")
    val = html.escape(val)
    val = val.replace("@@EM_OPEN@@", "<em>").replace("@@EM_CLOSE@@", "</em>")
    for idx, link in enumerate(urls):
        val = val.replace(f"@@URL{idx}@@", link)
    return val


def format_bib_authors(raw: str) -> str:
    if not raw:
        return ""
    # Split on top-level ' and '
    parts: List[str] = []
    buf: List[str] = []
    depth = 0
    i = 0
    while i < len(raw):
        ch = raw[i]
        if ch == "{":
            depth += 1
            buf.append(ch)
            i += 1
        elif ch == "}":
            depth = max(0, depth - 1)
            buf.append(ch)
            i += 1
        elif depth == 0 and raw[i : i + 5].lower() == " and ":
            parts.append("".join(buf).strip())
            buf = []
            i += 5
        else:
            buf.append(ch)
            i += 1
    if buf:
        parts.append("".join(buf).strip())
    cleaned = [clean_bib_value(p) for p in parts if p]
    if len(cleaned) == 1:
        return cleaned[0]
    if len(cleaned) == 2:
        return f"{cleaned[0]} and {cleaned[1]}"
    return ", ".join(cleaned[:-1]) + f", and {cleaned[-1]}"


def format_bib_entry(entry: Dict[str, str]) -> str:
    author = format_bib_authors(entry.get("author", ""))
    title = clean_bib_value(entry.get("title", ""))
    journal = clean_bib_value(entry.get("journal", ""))
    booktitle = clean_bib_value(entry.get("booktitle", ""))
    howpub = clean_bib_value(entry.get("howpublished", ""))
    publisher = clean_bib_value(entry.get("publisher", ""))
    volume = clean_bib_value(entry.get("volume", ""))
    number = clean_bib_value(entry.get("number", ""))
    pages = clean_bib_value(entry.get("pages", ""))
    year = clean_bib_value(entry.get("year", ""))
    note = clean_bib_value(entry.get("note", ""))

    pieces: List[str] = []
    if author:
        pieces.append(f"{author}.")
    if title:
        if entry.get("_type") == "book":
            pieces.append(f"<em>{title}</em>.")
        else:
            pieces.append(f"{title}.")
    if journal:
        jstr = f"<em>{journal}</em>"
        if volume:
            jstr += f", {volume}"
            if number:
                jstr += f"({number})"
        if pages:
            jstr += f":{pages}"
        if year:
            jstr += f", {year}"
        pieces.append(jstr + ".")
    elif booktitle:
        bstr = f"In <em>{booktitle}</em>"
        if pages:
            bstr += f", pp. {pages}"
        if publisher:
            bstr += f", {publisher}"
        if year:
            bstr += f", {year}"
        pieces.append(bstr + ".")
    else:
        tail: List[str] = []
        if howpub:
            tail.append(howpub)
        if publisher:
            tail.append(publisher)
        if year:
            tail.append(year)
        if tail:
            pieces.append(", ".join(tail) + ".")
    if note:
        pieces.append(note if note.endswith(".") else note + ".")
    return " ".join(pieces)


def author_sort_key(entry: Dict[str, str]) -> Tuple[str, str, str]:
    raw_author = decode_latex_accents(entry.get("author", "")).replace("{", "").replace("}", "")
    first = re.split(r"\s+and\s+", raw_author, flags=re.I)[0].strip()
    if "," in first:
        surname = first.split(",")[0].strip().lower()
    else:
        tokens = first.split()
        surname = tokens[-1].lower() if tokens else entry.get("_key", "").lower()
    return (surname, entry.get("year", ""), entry.get("_key", ""))


# ---------------------------------------------------------------------------
# Math & inline LaTeX renderer
# ---------------------------------------------------------------------------

MATH_SYMBOLS = [
    (r"\Longrightarrow", "⟹"),
    (r"\Rightarrow", "⇒"),
    (r"\Leftarrow", "⇐"),
    (r"\Longleftrightarrow", "⟺"),
    (r"\leftrightarrow", "↔"),
    (r"\to", "→"),
    (r"\rightarrow", "→"),
    (r"\leftarrow", "←"),
    (r"\sqsubseteq", "⊑"),
    (r"\sqsupseteq", "⊒"),
    (r"\le", "≤"),
    (r"\ge", "≥"),
    (r"\neq", "≠"),
    (r"\notin", "∉"),
    (r"\in", "∈"),
    (r"\times", "×"),
    (r"\cdot", "·"),
    (r"\circ", "∘"),
    (r"\vdash", "⊢"),
    (r"\land", "∧"),
    (r"\lor", "∨"),
    (r"\neg", "¬"),
    (r"\forall", "∀"),
    (r"\exists", "∃"),
    (r"\top", "⊤"),
    (r"\bot", "⊥"),
    (r"\mid", "∣"),
    (r"\alpha", "α"),
    (r"\beta", "β"),
    (r"\gamma", "γ"),
    (r"\kappa", "κ"),
    (r"\lambda", "λ"),
    (r"\sigma", "σ"),
    (r"\phi", "φ"),
    (r"\psi", "ψ"),
    (r"\omega", "ω"),
    (r"\qquad", "\u2003\u2003"),
    (r"\quad", "\u2003"),
    (r"\;", "\u2005"),
    (r"\,", "\u2009"),
    (r"\:", "\u2005"),
    (r"\!", ""),
    (r"\{", "{"),
    (r"\}", "}"),
    (r"\_", "_"),
]


def render_code_arg(arg: str) -> str:
    """Clean LaTeX escapes and inline math snippets inside \\code{...} / \\texttt{...}."""
    s = decode_latex_accents(arg)
    s = s.replace(r"\$", "@@LIT_DOLLAR@@")

    def repl_inline_math(m: re.Match[str]) -> str:
        inner = m.group(1)
        inner = re.sub(r"\^\\circ\b|\^\{\s*\\circ\s*\}", "°", inner)
        for latex_tok, uni in MATH_SYMBOLS:
            inner = re.sub(re.escape(latex_tok) + r"(?![A-Za-z])", uni, inner)
        return inner.replace("{,}", ",")

    s = re.sub(r"\$([^$]+)\$", repl_inline_math, s)
    s = re.sub(r"\\S(?:\{\})?", "§", s)
    s = (
        s.replace(r"\_", "_")
        .replace(r"\&", "&")
        .replace(r"\%", "%")
        .replace(r"\#", "#")
        .replace(r"\{", "{")
        .replace(r"\}", "}")
        .replace(r"\ ", " ")
        .replace("~", "\u00a0")
        .replace("@@LIT_DOLLAR@@", "$")
    )
    return html.escape(s)


def render_math(expr: str, display: bool = False) -> str:
    s = expr.strip()
    # Handle ordinal superscript ^\circ (e.g., n. 2^\circ -> n. 2°)
    s = re.sub(r"\^\{\s*\\circ\s*\}|\^\\circ(?![A-Za-z])", "°", s)
    # Thousands separator {,} in math mode
    s = s.replace("{,}", ",")
    # Escaped percent, ampersand, dollar, and explicit space inside math
    s = s.replace(r"\%", "%").replace(r"\&", "&").replace(r"\$", "$").replace(r"\ ", "\u00a0")

    # Handle \underbrace{A}_{B}
    while r"\underbrace" in s:
        idx = s.find(r"\underbrace")
        p = idx + len(r"\underbrace")
        while p < len(s) and s[p].isspace():
            p += 1
        top, p = read_balanced(s, p)
        bot = ""
        if p < len(s) and s[p] == "_":
            p += 1
            if p < len(s) and s[p] == "{":
                bot, p = read_balanced(s, p)
            elif p < len(s):
                bot = s[p]
                p += 1
        top_html = render_math(top, False)
        bot_html = render_math(bot, False)
        rep = (
            f'<span class="underbrace"><span class="ub-top">{top_html}</span>'
            f'<span class="ub-brace">⏟</span>'
            f'<span class="ub-bot">{bot_html}</span></span>'
        )
        s = s[:idx] + f"@@RAW_UB@@{len(rep)}@@" + rep + "@@END_UB@@" + s[p:]

    # Stash already-rendered raw chunks & \code / \text / \texttt
    stashed: List[str] = []

    def stash(html_frag: str) -> str:
        k = len(stashed)
        stashed.append(html_frag)
        return f"@@M{k}@@"

    def stash_ub(m: re.Match[str]) -> str:
        return stash(m.group(1))

    s = re.sub(r"@@RAW_UB@@\d+@@(.*?)@@END_UB@@", stash_ub, s, flags=re.S)

    for cmd, tag_open, tag_close in [
        (r"\code", '<code class="inline-code">', "</code>"),
        (r"\texttt", '<code class="inline-code">', "</code>"),
        (r"\text", '<span class="math-text">', "</span>"),
        (r"\mathrm", '<span class="math-rm">', "</span>"),
    ]:
        while cmd + "{" in s:
            idx = s.find(cmd + "{")
            arg, end_i = read_balanced(s, idx + len(cmd))
            if cmd in {r"\code", r"\texttt"}:
                rendered_arg = render_code_arg(arg)
            else:
                arg_clean = (
                    arg.replace(r"\_", "_")
                    .replace(r"\&", "&")
                    .replace(r"\%", "%")
                    .replace(r"\ ", " ")
                    .replace("~", "\u00a0")
                )
                rendered_arg = html.escape(arg_clean)
            s = s[:idx] + stash(f"{tag_open}{rendered_arg}{tag_close}") + s[end_i:]

    # Replace known math symbols before HTML escaping
    for latex_tok, uni in MATH_SYMBOLS:
        if latex_tok[-1].isalpha():
            s = re.sub(re.escape(latex_tok) + r"(?![A-Za-z])", uni, s)
        else:
            s = s.replace(latex_tok, uni)

    # Handle braced sub/superscripts
    while "_{" in s:
        idx = s.find("_{")
        arg, end_i = read_balanced(s, idx + 1)
        s = s[:idx] + stash(f"<sub>{render_math(arg, False)}</sub>") + s[end_i:]
    while "^{" in s:
        idx = s.find("^{")
        arg, end_i = read_balanced(s, idx + 1)
        s = s[:idx] + stash(f"<sup>{render_math(arg, False)}</sup>") + s[end_i:]

    # Single-char sub/superscripts (e.g. K_3, x^2, \le_t)
    s = re.sub(r"_([A-Za-z0-9])", lambda m: stash(f"<sub>{html.escape(m.group(1))}</sub>"), s)
    s = re.sub(r"\^([A-Za-z0-9*])", lambda m: stash(f"<sup>{html.escape(m.group(1))}</sup>"), s)

    s = html.escape(s)
    # Italicize standalone single Latin math variables
    s = re.sub(r"(?<![A-Za-z0-9@])([A-Za-z])(?![A-Za-z0-9@])", r"<var>\1</var>", s)

    for k in range(len(stashed) - 1, -1, -1):
        s = s.replace(f"@@M{k}@@", stashed[k])

    if display:
        return f'<div class="math-display">{s}</div>'
    return f'<span class="math-inline">{s}</span>'


class PaperRenderer:
    def __init__(self, tex: str, bib_entries: Dict[str, Dict[str, str]]):
        self.raw_tex = strip_tex_comments(tex)
        self.bib_entries = bib_entries
        self.labels: Dict[str, Tuple[str, str]] = {}
        self.cite_order: List[str] = []
        self.cite_numbers: Dict[str, int] = {}
        self.sec_num = 0
        self.subsec_num = 0
        self.subsubsec_num = 0
        self.table_num = 0
        self.thm_num = 0
        self.lst_num = 0
        self.toc: List[Tuple[int, str, str, str]] = []

    def _extract_command_arg(self, text: str, cmd: str) -> str:
        m = re.search(r"\\" + cmd + r"\s*\{", text)
        if not m:
            return ""
        arg, _ = read_balanced(text, m.end() - 1)
        return arg

    def _collect_citations_and_labels(self, body: str) -> None:
        # Collect all cited keys
        cited_keys = set()
        for m in re.finditer(r"\\cite\{([^}]+)\}", body):
            for k in m.group(1).split(","):
                k = k.strip()
                if k:
                    cited_keys.add(k)

        # Sort cited keys in plain BibTeX alphabetical order
        ordered = sorted(
            [k for k in cited_keys if k in self.bib_entries],
            key=lambda k: author_sort_key(self.bib_entries[k]),
        )
        for k in sorted(cited_keys):
            if k not in ordered:
                ordered.append(k)
        self.cite_order = ordered
        self.cite_numbers = {k: i + 1 for i, k in enumerate(ordered)}

        # Pass 1: Walk structural headers, tables, theorems, listings to record labels
        sec = subsec = subsub = tbl = thm = lst = 0
        token_re = re.compile(
            r"\\(section|subsection|subsubsection)\*?\{|"
            r"\\begin\{(table|theorem|proposition|definition|remark|lstlisting)\}|"
            r"\\label\{([^}]+)\}"
        )
        last_kind = ""
        last_num = ""
        last_anchor = ""
        pos = 0
        while pos < len(body):
            m = token_re.search(body, pos)
            if not m:
                break
            if m.group(1):
                lvl = m.group(1)
                if lvl == "section":
                    sec += 1
                    subsec = 0
                    subsub = 0
                    thm = 0
                    last_num = str(sec)
                    last_anchor = f"sec-{sec}"
                elif lvl == "subsection":
                    subsec += 1
                    subsub = 0
                    last_num = f"{sec}.{subsec}"
                    last_anchor = f"sec-{sec}-{subsec}"
                else:
                    subsub += 1
                    last_num = f"{sec}.{subsec}.{subsub}"
                    last_anchor = f"sec-{sec}-{subsec}-{subsub}"
                last_kind = lvl
                _, pos = read_balanced(body, m.end() - 1)
            elif m.group(2):
                env = m.group(2)
                pos = m.end()
                if env == "table":
                    tbl += 1
                    last_kind = "table"
                    last_num = str(tbl)
                    last_anchor = f"tab-{tbl}"
                elif env in {"theorem", "proposition", "definition", "remark"}:
                    thm += 1
                    last_kind = env
                    last_num = f"{sec}.{thm}"
                    last_anchor = f"thm-{sec}-{thm}"
                elif env == "lstlisting":
                    lst += 1
                    last_kind = "listing"
                    last_num = str(lst)
                    last_anchor = f"lst-{lst}"
                    # Check optional [...] for label={...}
                    if pos < len(body) and body[pos] == "[":
                        opts, pos = read_balanced(body, pos, "[", "]")
                        lm = re.search(r"label\s*=\s*\{?([A-Za-z0-9_:-]+)\}?", opts)
                        if lm:
                            self.labels[lm.group(1)] = (last_num, last_anchor)
                    end_idx = body.find(r"\end{lstlisting}", pos)
                    if end_idx != -1:
                        pos = end_idx + len(r"\end{lstlisting}")
            else:
                lbl = m.group(3).strip()
                if last_num:
                    self.labels[lbl] = (last_num, last_anchor)
                pos = m.end()

    def render_inline(self, text: str) -> str:
        s = decode_latex_accents(text)
        out: List[str] = []
        i = 0
        n = len(s)
        while i < n:
            # Display math \[ ... \]
            if s[i : i + 2] == r"\[":
                end = s.find(r"\]", i + 2)
                if end != -1:
                    out.append(render_math(s[i + 2 : end], display=True))
                    i = end + 2
                    continue
            # Inline math $ ... $
            if s[i] == "$":
                j = i + 1
                while j < n:
                    if s[j] == "\\" and j + 1 < n:
                        j += 2
                        continue
                    if s[j] == "$":
                        break
                    j += 1
                if j < n:
                    out.append(render_math(s[i + 1 : j], display=False))
                    i = j + 1
                    continue
            # Line break \\
            if s[i : i + 2] == r"\\":
                out.append("<br>")
                i += 2
                continue
            # Escaped characters
            if s[i] == "\\" and i + 1 < n and s[i + 1] in "&%$_#{} ":
                ch = s[i + 1]
                out.append("&nbsp;" if ch == " " else html.escape(ch))
                i += 2
                continue
            # Commands \cmd...
            if s[i] == "\\":
                cm = re.match(r"\\([A-Za-z]+)", s[i:])
                if cm:
                    cmd = cm.group(1)
                    j = i + cm.end()
                    if cmd == "S":
                        out.append("§")
                        if j < n and s[j : j + 2] == "{}":
                            j += 2
                        elif j < n and s[j] == " ":
                            out.append("\u00a0")
                            j += 1
                        i = j
                        continue
                    if cmd == "cic":
                        out.append('<span class="sc">CIC</span>')
                        if j < n and s[j : j + 2] == "{}":
                            j += 2
                        i = j
                        continue
                    if cmd == "cceo":
                        out.append('<span class="sc">CCEO</span>')
                        if j < n and s[j : j + 2] == "{}":
                            j += 2
                        i = j
                        continue
                    if cmd in {"noindent", "centering", "small", "footnotesize", "bfseries", "itshape", "ttfamily"}:
                        i = j
                        continue
                    if cmd in {"textbf", "emph", "textit", "textsc", "code", "texttt", "url", "cite", "ref", "label", "footnote"}:
                        while j < n and s[j].isspace():
                            j += 1
                        if j < n and s[j] == "{":
                            arg, j = read_balanced(s, j)
                            if cmd == "textbf":
                                out.append(f"<strong>{self.render_inline(arg)}</strong>")
                            elif cmd in {"emph", "textit"}:
                                out.append(f"<em>{self.render_inline(arg)}</em>")
                            elif cmd == "textsc":
                                out.append(f'<span class="sc">{self.render_inline(arg)}</span>')
                            elif cmd in {"code", "texttt"}:
                                out.append(f'<code class="inline-code">{render_code_arg(arg)}</code>')
                            elif cmd == "url":
                                u = arg.strip()
                                out.append(f'<a href="{html.escape(u, quote=True)}" class="url">{html.escape(u)}</a>')
                            elif cmd == "cite":
                                keys = [k.strip() for k in arg.split(",") if k.strip()]
                                links = []
                                for k in keys:
                                    num = self.cite_numbers.get(k)
                                    if num is not None:
                                        links.append(f'<a href="#ref-{html.escape(k)}" class="cite-link">{num}</a>')
                                    else:
                                        links.append(html.escape(k))
                                out.append("[" + ", ".join(links) + "]")
                            elif cmd == "ref":
                                lbl = arg.strip()
                                if lbl in self.labels:
                                    num, anc = self.labels[lbl]
                                    out.append(f'<a href="#{anc}" class="ref-link">{num}</a>')
                                else:
                                    out.append(f"[{html.escape(lbl)}]")
                            elif cmd == "label":
                                pass
                            elif cmd == "footnote":
                                out.append(f' <span class="footnote">({self.render_inline(arg)})</span>')
                            i = j
                            continue
                    if cmd == "href":
                        u, j = read_balanced(s, j)
                        lbl, j = read_balanced(s, j)
                        out.append(f'<a href="{html.escape(u.strip(), quote=True)}">{self.render_inline(lbl)}</a>')
                        i = j
                        continue
            # Typographic ligatures
            if s[i : i + 3] == "---":
                out.append("—")
                i += 3
                continue
            if s[i : i + 2] == "--":
                out.append("–")
                i += 2
                continue
            if s[i : i + 2] == "``":
                out.append("“")
                i += 2
                continue
            if s[i : i + 2] == "''":
                out.append("”")
                i += 2
                continue
            if s[i] == "~":
                out.append("&nbsp;")
                i += 1
                continue
            if s[i] in "{}":
                i += 1
                continue
            out.append(html.escape(s[i]))
            i += 1
        return "".join(out)

    def render_listing(self, opts: str, code: str) -> str:
        self.lst_num += 1
        anchor = f"lst-{self.lst_num}"
        caption_html = ""
        cm = re.search(r"caption\s*=\s*", opts)
        if cm:
            p = cm.end()
            if p < len(opts) and opts[p] == "{":
                cap, _ = read_balanced(opts, p)
                caption_html = f'<figcaption><strong>Listing {self.lst_num}.</strong> {self.render_inline(cap)}</figcaption>'
        # Apply literate substitutions matching paper/main.tex
        lit = code.strip("\n")
        for src, dst in [
            (r"\alpha", "α"),
            (r"\kappa", "κ"),
            (r"\notin", "∉"),
            (r"\in", "∈"),
            (r"\cdot", "·"),
            ("->", "→"),
            ("=>", "⇒"),
            ("!=", "≠"),
            ("<=", "≤"),
            (">=", "≥"),
            ("|-", "⊢"),
        ]:
            lit = lit.replace(src, dst)
        escaped = html.escape(lit)
        # Subtle Lean 4 keyword highlighting
        kw_re = re.compile(
            r"\b(inductive|structure|def|theorem|private|where|deriving|if|then|else|match|with|let|in|fun|by|namespace|end|open|import)\b"
        )
        highlighted_lines = []
        for line in escaped.splitlines():
            # Split line comment --
            cidx = line.find("--")
            if cidx != -1:
                head = kw_re.sub(r'<span class="kw">\1</span>', line[:cidx])
                tail = f'<span class="cmt">{line[cidx:]}</span>'
                highlighted_lines.append(head + tail)
            else:
                highlighted_lines.append(kw_re.sub(r'<span class="kw">\1</span>', line))
        body = "\n".join(highlighted_lines)
        return (
            f'<figure class="listing" id="{anchor}">\n'
            f'{caption_html}\n'
            f'<pre class="lean-code"><code>{body}</code></pre>\n'
            f'</figure>\n'
        )

    def render_table(self, inner: str) -> str:
        self.table_num += 1
        anchor = f"tab-{self.table_num}"
        caption = ""
        cm = re.search(r"\\caption\s*\{", inner)
        if cm:
            cap_raw, _ = read_balanced(inner, cm.end() - 1)
            caption = self.render_inline(cap_raw)

        # Find tabularx or tabular
        tm = re.search(r"\\begin\{(tabularx|tabular)\}", inner)
        if not tm:
            return ""
        env = tm.group(1)
        p = tm.end()
        if env == "tabularx":
            _, p = read_balanced(inner, p)  # {\textwidth}
        col_spec, p = read_balanced(inner, p)
        end_tag = rf"\end{{{env}}}"
        end_idx = inner.find(end_tag, p)
        tab_body = inner[p:end_idx] if end_idx != -1 else inner[p:]

        # Parse column alignments
        aligns: List[str] = []
        for ch in col_spec:
            if ch == "r":
                aligns.append("right")
            elif ch == "c":
                aligns.append("center")
            elif ch in {"l", "X", "p"}:
                aligns.append("left")

        # Split rows by \\
        raw_rows = re.split(r"\\\\(?:\s*\[[^\]]*\])?", tab_body)
        thead_rows: List[str] = []
        tbody_rows: List[str] = []
        in_head = True
        for raw_row in raw_rows:
            row = raw_row.strip()
            if not row:
                continue
            has_mid = r"\midrule" in row
            row = row.replace(r"\toprule", "").replace(r"\bottomrule", "")
            if has_mid:
                parts = row.split(r"\midrule")
                for pi, part in enumerate(parts):
                    part = part.strip()
                    if pi > 0:
                        in_head = False
                    if not part:
                        continue
                    tr = self._render_table_row(part, aligns, is_head=in_head)
                    if in_head:
                        thead_rows.append(tr)
                    else:
                        tbody_rows.append(tr)
                if len(parts) > 1 and not parts[-1].strip():
                    in_head = False
                continue
            row = row.strip()
            if not row:
                continue
            tr = self._render_table_row(row, aligns, is_head=in_head)
            if in_head:
                thead_rows.append(tr)
            else:
                tbody_rows.append(tr)

        thead_html = f"<thead>\n{''.join(thead_rows)}</thead>\n" if thead_rows else ""
        tbody_html = f"<tbody>\n{''.join(tbody_rows)}</tbody>\n"
        return (
            f'<figure class="table-wrap" id="{anchor}">\n'
            f'<figcaption><strong>Table {self.table_num}.</strong> {caption}</figcaption>\n'
            f'<div class="table-scroll">\n'
            f'<table class="booktabs">\n{thead_html}{tbody_html}</table>\n'
            f'</div>\n'
            f'</figure>\n'
        )

    def _split_unescaped_amp(self, row: str) -> List[str]:
        cells: List[str] = []
        buf: List[str] = []
        depth = 0
        i = 0
        while i < len(row):
            if row[i] == "\\" and i + 1 < len(row):
                buf.append(row[i : i + 2])
                i += 2
                continue
            if row[i] == "{":
                depth += 1
            elif row[i] == "}":
                depth = max(0, depth - 1)
            elif row[i] == "&" and depth == 0:
                cells.append("".join(buf).strip())
                buf = []
                i += 1
                continue
            buf.append(row[i])
            i += 1
        cells.append("".join(buf).strip())
        return cells

    def _render_table_row(self, row: str, aligns: List[str], is_head: bool) -> str:
        cells = self._split_unescaped_amp(row)
        tag = "th" if is_head else "td"
        out_cells: List[str] = []
        col_i = 0
        for cell in cells:
            mc = re.match(r"\\multicolumn\s*\{(\d+)\}\s*\{([^}]*)\}\s*\{", cell)
            if mc:
                span = int(mc.group(1))
                al_raw = mc.group(2)
                al = "right" if "r" in al_raw else ("center" if "c" in al_raw else "left")
                content, _ = read_balanced(cell, mc.end() - 1)
                out_cells.append(f'<{tag} colspan="{span}" class="al-{al}">{self.render_inline(content)}</{tag}>')
                col_i += span
            else:
                al = aligns[col_i] if col_i < len(aligns) else "left"
                out_cells.append(f'<{tag} class="al-{al}">{self.render_inline(cell)}</{tag}>')
                col_i += 1
        return f"<tr>{''.join(out_cells)}</tr>\n"

    def render_list(self, env: str, inner: str) -> str:
        tag = "ol" if env == "enumerate" else "ul"
        # Strip optional [...] right after \begin{enumerate}
        s = inner.lstrip()
        if s.startswith("["):
            _, end_i = read_balanced(s, 0, "[", "]")
            s = s[end_i:]
        # Split on top-level \item
        items: List[str] = []
        buf: List[str] = []
        depth = 0
        i = 0
        n = len(s)
        while i < n:
            if s.startswith(r"\begin{itemize}", i) or s.startswith(r"\begin{enumerate}", i):
                depth += 1
            elif s.startswith(r"\end{itemize}", i) or s.startswith(r"\end{enumerate}", i):
                depth = max(0, depth - 1)
            elif depth == 0 and re.match(r"\\item(?![A-Za-z])", s[i:]):
                if buf:
                    items.append("".join(buf).strip())
                buf = []
                i += 5
                continue
            buf.append(s[i])
            i += 1
        if buf:
            items.append("".join(buf).strip())
        li_html = "".join(f"<li>{self.render_blocks(it, inline_first=True)}</li>\n" for it in items if it)
        return f"<{tag} class=\"paper-list\">\n{li_html}</{tag}>\n"

    def render_blocks(self, text: str, inline_first: bool = False) -> str:
        out: List[str] = []
        para_buf: List[str] = []

        def flush_para() -> None:
            joined = " ".join(x.strip() for x in para_buf if x.strip()).strip()
            para_buf.clear()
            if not joined:
                return
            if inline_first and not out:
                out.append(self.render_inline(joined))
            else:
                out.append(f"<p>{self.render_inline(joined)}</p>\n")

        i = 0
        n = len(text)
        block_re = re.compile(
            r"\\(section|subsection|subsubsection|paragraph)\*?\{|"
            r"\\begin\{(abstract|table|theorem|proposition|definition|remark|lstlisting|itemize|enumerate)\}|"
            r"\\\[|"
            r"\\bibliography\{[^}]+\}|"
            r"\\bibliographystyle\{[^}]+\}|"
            r"\\maketitle|"
            r"\\label\{[^}]+\}"
        )

        while i < n:
            m = block_re.search(text, i)
            if not m:
                self._append_text_paragraphs(text[i:], para_buf, flush_para)
                break
            if m.start() > i:
                self._append_text_paragraphs(text[i : m.start()], para_buf, flush_para)

            full = m.group(0)
            if full.startswith((r"\bibliography", r"\bibliographystyle", r"\maketitle", r"\label")):
                i = m.end()
                continue

            if full == r"\[":
                end = text.find(r"\]", m.end())
                if end != -1:
                    flush_para()
                    out.append(render_math(text[m.end() : end], display=True) + "\n")
                    i = end + 2
                    continue

            if m.group(1):
                lvl = m.group(1)
                title_raw, next_i = read_balanced(text, m.end() - 1)
                flush_para()
                if lvl == "section":
                    self.sec_num += 1
                    self.subsec_num = 0
                    self.subsubsec_num = 0
                    self.thm_num = 0
                    num = str(self.sec_num)
                    anc = f"sec-{self.sec_num}"
                    title_h = self.render_inline(title_raw)
                    self.toc.append((1, num, title_h, anc))
                    out.append(f'<h2 id="{anc}"><span class="sec-num">{num}</span> {title_h}</h2>\n')
                elif lvl == "subsection":
                    self.subsec_num += 1
                    self.subsubsec_num = 0
                    num = f"{self.sec_num}.{self.subsec_num}"
                    anc = f"sec-{self.sec_num}-{self.subsec_num}"
                    title_h = self.render_inline(title_raw)
                    self.toc.append((2, num, title_h, anc))
                    out.append(f'<h3 id="{anc}"><span class="sec-num">{num}</span> {title_h}</h3>\n')
                elif lvl == "subsubsection":
                    self.subsubsec_num += 1
                    num = f"{self.sec_num}.{self.subsec_num}.{self.subsubsec_num}"
                    anc = f"sec-{self.sec_num}-{self.subsec_num}-{self.subsubsec_num}"
                    out.append(f'<h4 id="{anc}"><span class="sec-num">{num}</span> {self.render_inline(title_raw)}</h4>\n')
                else:
                    # \paragraph{Title} merges as bold run-in heading with the immediately following text
                    para_buf.append(f"\\textbf{{{title_raw}}}")
                i = next_i
                continue

            if m.group(2):
                env = m.group(2)
                flush_para()
                end_pos = self._find_matching_end(text, env, m.end())
                inner = text[m.end() : end_pos]
                i = end_pos + len(rf"\end{{{env}}}")
                if env == "abstract":
                    out.append(f'<section class="abstract"><h2>Abstract</h2>\n{self.render_blocks(inner)}</section>\n')
                elif env == "table":
                    # Strip optional placement [t] / [htbp]
                    s_in = inner.lstrip()
                    if s_in.startswith("["):
                        _, pe = read_balanced(s_in, 0, "[", "]")
                        s_in = s_in[pe:]
                    out.append(self.render_table(s_in))
                elif env in {"theorem", "proposition", "definition", "remark"}:
                    self.thm_num += 1
                    num = f"{self.sec_num}.{self.thm_num}"
                    anc = f"thm-{self.sec_num}-{self.thm_num}"
                    s_in = inner.lstrip()
                    opt_title = ""
                    if s_in.startswith("["):
                        opt_raw, pe = read_balanced(s_in, 0, "[", "]")
                        opt_title = f" ({self.render_inline(opt_raw)})"
                        s_in = s_in[pe:]
                    label_cap = env.capitalize()
                    body_html = self.render_blocks(s_in, inline_first=True)
                    out.append(
                        f'<div class="theorem-box {env}" id="{anc}">'
                        f'<span class="thm-head">{label_cap} {num}{opt_title}.</span> '
                        f'{body_html}</div>\n'
                    )
                elif env == "lstlisting":
                    s_in = inner
                    opts = ""
                    if s_in.lstrip().startswith("["):
                        ls = len(s_in) - len(s_in.lstrip())
                        opts, pe = read_balanced(s_in, ls, "[", "]")
                        s_in = s_in[pe:]
                    out.append(self.render_listing(opts, s_in))
                elif env in {"itemize", "enumerate"}:
                    out.append(self.render_list(env, inner))
                continue

        flush_para()
        return "".join(out)

    def _append_text_paragraphs(self, chunk: str, para_buf: List[str], flush_para) -> None:
        # Split on blank lines
        segs = re.split(r"\n\s*\n", chunk)
        for idx, seg in enumerate(segs):
            if idx > 0:
                flush_para()
            if seg.strip():
                para_buf.append(seg)

    def _find_matching_end(self, text: str, env: str, start: int) -> int:
        depth = 1
        pat = re.compile(rf"\\(begin|end)\{{{re.escape(env)}\}}")
        pos = start
        while pos < len(text):
            m = pat.search(text, pos)
            if not m:
                return len(text)
            if m.group(1) == "begin":
                depth += 1
            else:
                depth -= 1
                if depth == 0:
                    return m.start()
            pos = m.end()
        return len(text)

    def render_references(self) -> str:
        items = []
        for key in self.cite_order:
            num = self.cite_numbers[key]
            entry = self.bib_entries.get(key)
            formatted = format_bib_entry(entry) if entry else html.escape(key)
            items.append(
                f'<li id="ref-{html.escape(key)}" value="{num}">'
                f'<span class="ref-num">[{num}]</span> '
                f'<span class="ref-body">{formatted}</span></li>'
            )
        return (
            '<section class="references" id="sec-references">\n'
            '<h2>References</h2>\n'
            '<ol class="bib-list">\n' + "\n".join(items) + "\n</ol>\n</section>\n"
        )

    def render_document(self) -> str:
        doc_m = re.search(r"\\begin\{document\}(.*?)\\end\{document\}", self.raw_tex, flags=re.S)
        if not doc_m:
            raise ValueError("Could not find \\begin{document} ... \\end{document}")
        preamble = self.raw_tex[: doc_m.start()]
        body = doc_m.group(1)

        title_raw = self._extract_command_arg(preamble, "title")
        author_raw = self._extract_command_arg(preamble, "author")
        date_raw = self._extract_command_arg(preamble, "date")

        self._collect_citations_and_labels(body)

        title_html = self.render_inline(title_raw)
        author_html = self.render_inline(author_raw)
        date_html = self.render_inline(date_raw)
        body_html = self.render_blocks(body)
        refs_html = self.render_references()

        plain_title = re.sub(r"<[^>]+>", "", title_html).replace("\n", " ").strip()

        toc_items = "\n".join(
            f'<li class="toc-l{lvl}"><a href="#{anc}"><span class="toc-num">{num}</span> {ttl}</a></li>'
            for lvl, num, ttl, anc in self.toc
            if lvl == 1
        )

        return f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<link rel="icon" type="image/svg+xml" href="../favicon.svg">
<title>{html.escape(plain_title)}</title>
<style>
  @page {{
    size: letter;
    margin: 0.85in 0.85in 0.9in 0.85in;
  }}
  :root {{
    --ink: #161616;
    --muted: #4b4b4b;
    --rule: #222222;
    --rule-light: #c8c8c8;
    --bg: #ffffff;
    --code-bg: #f7f7f5;
    --accent: #1d3b72;
  }}
  * {{ box-sizing: border-box; }}
  body {{
    font-family: "Times New Roman", "STIX Two Text", "Liberation Serif", Georgia, serif;
    font-size: 11pt;
    line-height: 1.48;
    color: var(--ink);
    background: var(--bg);
    margin: 0 auto;
    padding: 36px 40px 56px;
    max-width: 780px;
    text-rendering: optimizeLegibility;
  }}
  header.paper-header {{
    text-align: center;
    margin-bottom: 24px;
    padding-bottom: 14px;
    border-bottom: 1px solid var(--rule-light);
  }}
  header.paper-header h1 {{
    font-size: 17pt;
    line-height: 1.28;
    font-weight: 400;
    margin: 0 0 12px;
  }}
  header.paper-header .authors {{
    font-size: 11pt;
    color: var(--ink);
    margin: 0 0 6px;
  }}
  header.paper-header .date {{
    font-size: 10pt;
    color: var(--muted);
  }}
  nav.toc-nav {{
    margin: 18px 0 22px;
    padding: 10px 14px;
    border-top: 1px solid var(--rule-light);
    border-bottom: 1px solid var(--rule-light);
    font-size: 9.5pt;
    background: #fbfbfa;
  }}
  nav.toc-nav .toc-title {{
    font-weight: 700;
    text-transform: uppercase;
    letter-spacing: 0.06em;
    font-size: 8.5pt;
    color: var(--muted);
    margin-bottom: 6px;
  }}
  nav.toc-nav ul {{
    list-style: none;
    margin: 0;
    padding: 0;
    columns: 2;
    column-gap: 24px;
  }}
  nav.toc-nav li {{
    margin: 2px 0;
    break-inside: avoid;
  }}
  nav.toc-nav a {{ color: var(--accent); text-decoration: none; }}
  nav.toc-nav a:hover {{ text-decoration: underline; }}
  section.abstract {{
    margin: 0 28px 22px;
    font-size: 10pt;
    line-height: 1.44;
  }}
  section.abstract h2 {{
    text-align: center;
    font-size: 10.5pt;
    font-weight: 700;
    margin: 0 0 8px;
    border: none;
  }}
  h2 {{
    font-size: 13.5pt;
    font-weight: 700;
    margin: 24px 0 8px;
    page-break-after: avoid;
    break-after: avoid;
  }}
  h3 {{
    font-size: 11.5pt;
    font-weight: 700;
    margin: 16px 0 6px;
    page-break-after: avoid;
    break-after: avoid;
  }}
  h4 {{
    font-size: 11pt;
    font-weight: 700;
    font-style: italic;
    margin: 12px 0 4px;
    page-break-after: avoid;
    break-after: avoid;
  }}
  .sec-num {{ margin-right: 6px; }}
  p {{
    margin: 0 0 9px;
    text-align: justify;
    hyphens: auto;
  }}
  a {{ color: var(--accent); text-decoration: none; }}
  a:hover {{ text-decoration: underline; }}
  .sc {{ font-variant: small-caps; letter-spacing: 0.03em; }}
  code.inline-code {{
    font-family: "Courier New", Courier, "Liberation Mono", monospace;
    font-size: 9.2pt;
    background: #f4f4f1;
    padding: 0.5px 3px;
    border-radius: 2px;
  }}
  .paper-list {{
    margin: 6px 0 11px 0;
    padding-left: 22px;
  }}
  .paper-list li {{
    margin: 4px 0;
    text-align: justify;
  }}
  .theorem-box {{
    margin: 12px 0;
    padding: 8px 12px;
    border-left: 2.5px solid var(--rule);
    background: #fafaf8;
    font-style: italic;
    page-break-inside: avoid;
    break-inside: avoid;
  }}
  .theorem-box .thm-head {{
    font-style: normal;
    font-weight: 700;
  }}
  .theorem-box code.inline-code {{ font-style: normal; }}
  .math-display {{
    text-align: center;
    margin: 10px 0;
    font-size: 10.8pt;
    font-style: normal;
  }}
  .math-inline var, .math-display var {{ font-style: italic; }}
  .underbrace {{
    display: inline-flex;
    flex-direction: column;
    align-items: center;
    vertical-align: middle;
    line-height: 1.1;
  }}
  .ub-brace {{ font-size: 9pt; margin: -2px 0; }}
  .ub-bot {{ font-size: 8.5pt; color: var(--muted); }}
  figure.listing {{
    margin: 14px 0;
    page-break-inside: avoid;
    break-inside: avoid;
  }}
  figure.listing figcaption {{
    font-size: 9.5pt;
    margin-bottom: 5px;
    color: var(--ink);
  }}
  pre.lean-code {{
    font-family: "Courier New", Courier, "Liberation Mono", monospace;
    font-size: 8.3pt;
    line-height: 1.38;
    background: var(--code-bg);
    border: 1px solid #c6c6c2;
    padding: 8px 10px;
    margin: 0;
    overflow-x: auto;
    white-space: pre-wrap;
    word-break: break-word;
  }}
  pre.lean-code .kw {{ font-weight: 700; color: #163b7a; }}
  pre.lean-code .cmt {{ font-style: italic; color: #5b5b5b; }}
  figure.table-wrap {{
    margin: 16px 0;
    page-break-inside: avoid;
    break-inside: avoid;
  }}
  figure.table-wrap figcaption {{
    font-size: 9.5pt;
    margin-bottom: 6px;
    text-align: left;
  }}
  @media screen {{
    .table-scroll {{
      overflow-x: auto;
      -webkit-overflow-scrolling: touch;
      max-width: 100%;
    }}
    .math-display {{
      overflow-x: auto;
      max-width: 100%;
    }}
  }}
  table.booktabs {{
    width: 100%;
    border-collapse: collapse;
    font-size: 9pt;
    line-height: 1.32;
    border-top: 2px solid var(--rule);
    border-bottom: 2px solid var(--rule);
  }}
  table.booktabs thead tr:last-child th {{
    border-bottom: 1px solid var(--rule);
  }}
  table.booktabs th, table.booktabs td {{
    padding: 4.5px 6px;
    vertical-align: top;
  }}
  table.booktabs th {{ font-weight: 700; }}
  table.booktabs tr {{ page-break-inside: avoid; break-inside: avoid; }}
  .al-left {{ text-align: left; }}
  .al-right {{ text-align: right; font-variant-numeric: tabular-nums; }}
  .al-center {{ text-align: center; }}
  section.references {{
    margin-top: 26px;
    border-top: 1px solid var(--rule-light);
    padding-top: 8px;
  }}
  ol.bib-list {{
    list-style: none;
    padding: 0;
    margin: 8px 0 0;
    font-size: 9.2pt;
    line-height: 1.38;
  }}
  ol.bib-list li {{
    display: flex;
    gap: 8px;
    margin-bottom: 6px;
    text-align: left;
    page-break-inside: avoid;
    break-inside: avoid;
  }}
  ol.bib-list .ref-num {{
    min-width: 28px;
    font-variant-numeric: tabular-nums;
    color: var(--muted);
  }}
  .url {{ overflow-wrap: break-word; }}
  @media screen and (max-width: 640px) {{
    body {{
      padding: 18px 16px 40px;
      font-size: 10.2pt;
    }}
    nav.toc-nav ul {{
      columns: 1;
    }}
    section.abstract {{
      margin: 0 4px 18px;
    }}
    code.inline-code {{
      overflow-wrap: anywhere;
    }}
  }}
  @media print {{
    body {{
      padding: 0;
      max-width: none;
      font-size: 10.2pt;
    }}
    nav.toc-nav {{ display: none; }}
    .table-scroll {{ display: contents; }}
    a {{ color: var(--ink); text-decoration: none; }}
  }}
</style>
</head>
<body>
<header class="paper-header">
  <h1>{title_html}</h1>
  <div class="authors">{author_html}</div>
  <div class="date">{date_html}</div>
</header>
<nav class="toc-nav" aria-label="Table of Contents">
  <div class="toc-title">Contents</div>
  <ul>
{toc_items}
    <li class="toc-l1"><a href="#sec-references"><span class="toc-num">§</span> References</a></li>
  </ul>
</nav>
<main>
{body_html}
{refs_html}
</main>
</body>
</html>
"""


def find_chrome() -> Optional[str]:
    candidates = [
        "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome",
        "google-chrome",
        "google-chrome-stable",
        "chromium",
        "chromium-browser",
    ]
    for cand in candidates:
        if os.path.isfile(cand) and os.access(cand, os.X_OK):
            return cand
        found = shutil.which(cand)
        if found:
            return found
    return None


def compile_pdf(html_path: Path, pdf_path: Path) -> int:
    chrome = find_chrome()
    if not chrome:
        raise RuntimeError("Google Chrome / Chromium not found for --pdf rendering.")
    pdf_path.parent.mkdir(parents=True, exist_ok=True)
    cmd = [
        chrome,
        "--headless=new",
        "--disable-gpu",
        "--no-sandbox",
        "--no-pdf-header-footer",
        f"--print-to-pdf={pdf_path.resolve()}",
        html_path.resolve().as_uri(),
    ]
    res = subprocess.run(cmd, capture_output=True, text=True)
    if res.returncode != 0 or not pdf_path.exists():
        raise RuntimeError(f"Chrome PDF export failed (rc={res.returncode}): {res.stderr}")
    raw = pdf_path.read_bytes()
    if not raw.startswith(b"%PDF-"):
        raise RuntimeError(f"{pdf_path} is not a valid PDF file.")
    # Count PDF pages via /Type /Page (excluding /Type /Pages)
    pages = len(re.findall(rb"/Type\s*/Page(?![a-zA-Z])", raw))
    return pages


def audit_html(html_text: str) -> List[str]:
    body = html_text.split("<main>", 1)[-1]
    # Remove code blocks where raw Lean symbols might exist
    body_no_code = re.sub(r"<pre class=\"lean-code\">.*?</pre>", "", body, flags=re.S)
    leaked: List[str] = []
    # Check for ANY remaining LaTeX command (\cmd) or explicit backslash-space (\ )
    for m in re.finditer(r"\\[A-Za-z]+|\\ ", body_no_code):
        leaked.append(m.group(0))
    # Check for unresolved [sec:...] / [tab:...] / [lst:...] / [thm:...] refs
    for m in re.finditer(r"\[(?:sec|tab|lst|thm):[^\]]+\]", body_no_code):
        leaked.append(m.group(0))
    # Check for any unexpanded internal renderer placeholders (e.g. @@M1@@)
    for m in re.finditer(r"@@[A-Z0-9_]+@@", body_no_code):
        leaked.append(m.group(0))
    return sorted(set(leaked))


def main() -> int:
    ap = argparse.ArgumentParser(description="Render paper/main.tex + references.bib to HTML and optional PDF.")
    ap.add_argument("--tex", type=Path, default=DEFAULT_TEX)
    ap.add_argument("--bib", type=Path, default=DEFAULT_BIB)
    ap.add_argument("--html", type=Path, default=DEFAULT_HTML)
    ap.add_argument("--pdf", action="store_true", help="Also compile docs/paper.pdf via headless Chrome.")
    ap.add_argument("--pdf-out", type=Path, default=DEFAULT_PDF)
    args = ap.parse_args()

    tex_src = args.tex.read_text(encoding="utf-8")
    bib_entries = parse_bib(args.bib.read_text(encoding="utf-8"))
    renderer = PaperRenderer(tex_src, bib_entries)
    out_html = renderer.render_document()

    leaks = audit_html(out_html)
    if leaks:
        print(f"ERROR: Unrendered LaTeX commands detected in HTML: {leaks}", file=sys.stderr)
        return 1

    args.html.parent.mkdir(parents=True, exist_ok=True)
    args.html.write_text(out_html, encoding="utf-8")
    print(
        f"Rendered {args.html.relative_to(REPO_ROOT)} "
        f"({len(out_html):,} bytes, {renderer.sec_num} sections, "
        f"{renderer.table_num} tables, {len(renderer.cite_order)} references)"
    )

    if args.pdf:
        pages = compile_pdf(args.html, args.pdf_out)
        size = args.pdf_out.stat().st_size
        print(
            f"Compiled {args.pdf_out.relative_to(REPO_ROOT)} "
            f"({size:,} bytes, {pages} pages)"
        )
    return 0


if __name__ == "__main__":
    sys.exit(main())
