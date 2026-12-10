import React from 'react'

const LEAN_KEYWORDS = new Set([
  'theorem',
  'lemma',
  'def',
  'structure',
  'inductive',
  'abbrev',
  'namespace',
  'end',
  'import',
  'open',
  'section',
  'where',
  'deriving',
  'private',
  'protected',
  'noncomputable',
  'instance',
  'class',
  'example',
  'if',
  'then',
  'else',
  'match',
  'with',
  'let',
  'in',
  'fun',
  'do',
  'return',
  'by',
  'forall',
  'Prop',
  'Type',
  'Sort',
  'true',
  'false',
  'none',
  'some',
])

const LEAN_TACTICS = new Set([
  'cases',
  'rcases',
  'simp',
  'simp_all',
  'decide',
  'omega',
  'exact',
  'refine',
  'apply',
  'rw',
  'rfl',
  'have',
  'unfold',
  'intro',
  'intros',
  'rintro',
  'subst',
  'constructor',
  'left',
  'right',
  'contradiction',
  'trivial',
  'split',
  'induction',
  'dsimp',
  'change',
  'obtain',
  'use',
  'exists',
  'ext',
  'funext',
  'congr',
  'ring',
  'linarith',
  'revert',
  'clear',
  'rename_i',
  'try',
  'all_goals',
  'first',
  'done',
])

interface Token {
  type: 'plain' | 'kw' | 'tactic' | 'type' | 'ctor' | 'comment' | 'doc' | 'string' | 'num' | 'op'
  text: string
}

function tokenizeLeanLine(
  line: string,
  inBlockComment: { depth: number; isDoc: boolean }
): Token[] {
  const tokens: Token[] = []
  let i = 0
  const n = line.length

  const push = (type: Token['type'], text: string) => {
    if (!text) return
    const prev = tokens[tokens.length - 1]
    if (prev && prev.type === type) {
      prev.text += text
    } else {
      tokens.push({ type, text })
    }
  }

  while (i < n) {
    if (inBlockComment.depth > 0) {
      const start = i
      while (i < n && inBlockComment.depth > 0) {
        if (line[i] === '/' && line[i + 1] === '-') {
          inBlockComment.depth++
          i += 2
        } else if (line[i] === '-' && line[i + 1] === '/') {
          inBlockComment.depth--
          i += 2
        } else {
          i++
        }
      }
      push(inBlockComment.isDoc ? 'doc' : 'comment', line.slice(start, i))
      continue
    }

    const ch = line[i]
    const next = line[i + 1]

    if (ch === '-' && next === '-') {
      push('comment', line.slice(i))
      break
    }

    if (ch === '/' && next === '-') {
      const isDoc = line[i + 2] === '-' || line[i + 2] === '!'
      inBlockComment.depth = 1
      inBlockComment.isDoc = isDoc
      const start = i
      i += 2
      while (i < n && inBlockComment.depth > 0) {
        if (line[i] === '/' && line[i + 1] === '-') {
          inBlockComment.depth++
          i += 2
        } else if (line[i] === '-' && line[i + 1] === '/') {
          inBlockComment.depth--
          i += 2
        } else {
          i++
        }
      }
      push(isDoc ? 'doc' : 'comment', line.slice(start, i))
      continue
    }

    if (ch === '"') {
      const start = i
      i++
      while (i < n) {
        if (line[i] === '\\') {
          i += 2
        } else if (line[i] === '"') {
          i++
          break
        } else {
          i++
        }
      }
      push('string', line.slice(start, i))
      continue
    }

    // #eval / #check / #print commands
    if (ch === '#' && /[a-zA-Z]/.test(next || '')) {
      let j = i + 1
      while (j < n && /[a-zA-Z0-9_]/.test(line[j])) j++
      push('kw', line.slice(i, j))
      i = j
      continue
    }

    if (ch === '@' && next === '[') {
      const close = line.indexOf(']', i + 2)
      if (close !== -1) {
        push('tactic', line.slice(i, close + 1))
        i = close + 1
        continue
      }
    }

    if (ch === '.' && /[a-zA-Z_]/.test(next || '')) {
      const prevCh = i > 0 ? line[i - 1] : ' '
      if (!/[a-zA-Z0-9_)]/.test(prevCh)) {
        let j = i + 1
        while (j < n && /[a-zA-Z0-9_']/.test(line[j])) j++
        push('ctor', line.slice(i, j))
        i = j
        continue
      }
    }

    if (/[0-9]/.test(ch) && (i === 0 || !/[a-zA-Z0-9_']/.test(line[i - 1]))) {
      let j = i
      while (j < n && /[0-9]/.test(line[j])) j++
      push('num', line.slice(i, j))
      i = j
      continue
    }

    if (/[a-zA-Z_]/.test(ch)) {
      let j = i
      while (j < n && /[a-zA-Z0-9_']/.test(line[j])) j++
      const word = line.slice(i, j)
      if (LEAN_KEYWORDS.has(word)) {
        push('kw', word)
      } else if (LEAN_TACTICS.has(word)) {
        push('tactic', word)
      } else if (/^[A-Z]/.test(word)) {
        push('type', word)
      } else {
        push('plain', word)
      }
      i = j
      continue
    }

    if ('→↔∧∨¬∀∃≥≤≠⟨⟩⊢·|:=!'.includes(ch)) {
      if (ch === ':' && next === '=') {
        push('op', ':=')
        i += 2
        continue
      }
      if (ch === '=' && next === '>') {
        push('op', '=>')
        i += 2
        continue
      }
      push('op', ch)
      i++
      continue
    }

    push('plain', ch)
    i++
  }

  return tokens
}

const TOKEN_STYLE: Record<Token['type'], React.CSSProperties> = {
  plain: { color: 'var(--ink)' },
  kw: { color: 'var(--syn-kw)', fontWeight: 600 },
  tactic: { color: 'var(--syn-tactic)', fontWeight: 500 },
  type: { color: 'var(--syn-type)', fontWeight: 500 },
  ctor: { color: 'var(--syn-ctor)' },
  comment: { color: 'var(--syn-comment)', fontStyle: 'italic' },
  doc: { color: 'var(--syn-doc)', fontStyle: 'italic' },
  string: { color: 'var(--syn-string)' },
  num: { color: 'var(--syn-num)' },
  op: { color: 'var(--syn-op)' },
}

export const LeanCodeBlock: React.FC<{
  code: string
  startLine?: number
  showLineNumbers?: boolean
}> = ({ code, startLine = 1, showLineNumbers = true }) => {
  const lines = code.split('\n')
  const state = { depth: 0, isDoc: false }

  return (
    <div
      className="font-mono-code max-w-full overflow-x-auto border text-[13px] leading-[1.52]"
      style={{
        backgroundColor: 'var(--bg-code)',
        borderColor: 'var(--rule)',
      }}
    >
      <table className="w-full border-collapse">
        <tbody>
          {lines.map((line, idx) => {
            const tokens = tokenizeLeanLine(line, state)
            return (
              <tr key={idx}>
                {showLineNumbers && (
                  <td
                    className="select-none border-r px-2 py-0 text-right align-top text-[12px]"
                    style={{
                      backgroundColor: 'var(--bg-subtle)',
                      borderColor: 'var(--rule)',
                      color: 'var(--ink-muted)',
                      minWidth: '3.2rem',
                    }}
                  >
                    {startLine + idx}
                  </td>
                )}
                <td className="whitespace-pre px-3 py-0 align-top">
                  {tokens.length === 0
                    ? '\u00A0'
                    : tokens.map((tok, ti) => (
                        <span key={ti} style={TOKEN_STYLE[tok.type]}>
                          {tok.text}
                        </span>
                      ))}
                </td>
              </tr>
            )
          })}
        </tbody>
      </table>
    </div>
  )
}

/**
 * Renders inline *italics*, **bold**, and `code` inside scholarly docstrings and titles.
 */
export const InlineRichText: React.FC<{ text: string }> = ({ text }) => {
  const normalized = text.replace(/\$K_3\$/g, 'K₃')
  const parts = normalized.split(/(\*\*[^*]+\*\*|\*[^*]+\*|`[^`]+`)/g)
  return (
    <>
      {parts.map((part, idx) => {
        if (part.startsWith('**') && part.endsWith('**')) {
          return (
            <strong key={idx} className="font-semibold" style={{ color: 'var(--ink)' }}>
              {part.slice(2, -2)}
            </strong>
          )
        }
        if (part.startsWith('*') && part.endsWith('*')) {
          return (
            <em key={idx} className="italic">
              {part.slice(1, -1)}
            </em>
          )
        }
        if (part.startsWith('`') && part.endsWith('`')) {
          return (
            <code
              key={idx}
              className="font-mono-code px-1 text-[0.9em]"
              style={{ backgroundColor: 'var(--bg-hover)', color: 'var(--accent)' }}
            >
              {part.slice(1, -1)}
            </code>
          )
        }
        return <React.Fragment key={idx}>{part}</React.Fragment>
      })}
    </>
  )
}

export const FormattedDocText: React.FC<{ text: string; className?: string }> = ({
  text,
  className = '',
}) => {
  if (!text) return null
  const paragraphs = text.split(/\n\n+/)
  return (
    <div className={`space-y-1.5 ${className}`}>
      {paragraphs.map((para, pIdx) => {
        const cleanPara = para.replace(/\n(?!\s*[-*•\d])/g, ' ')
        return (
          <p key={pIdx} className="whitespace-pre-line">
            <InlineRichText text={cleanPara} />
          </p>
        )
      })}
    </div>
  )
}
