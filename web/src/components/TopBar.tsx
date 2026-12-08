import React from 'react'
import type { MainTab } from '../types/canon'

interface TopBarProps {
  activeTab: MainTab
  onTabChange: (tab: MainTab) => void
  darkMode: boolean
  onToggleDark: () => void
  quickQuery: string
  onQuickQueryChange: (q: string) => void
  onQuickSearchSubmit: (q: string) => void
}

const TABS: { id: MainTab; label: string }[] = [
  { id: 'calculator', label: 'Calculator' },
  { id: 'index', label: 'Index' },
  { id: 'canons', label: 'Canons' },
  { id: 'analysis', label: 'Analysis' },
  { id: 'cases', label: 'Cases' },
  { id: 'audit', label: 'Audit' },
]

export const TopBar: React.FC<TopBarProps> = ({
  activeTab,
  onTabChange,
  darkMode,
  onToggleDark,
  quickQuery,
  onQuickQueryChange,
  onQuickSearchSubmit,
}) => {
  return (
    <header
      className="sticky top-0 z-40 border-b"
      style={{
        backgroundColor: 'var(--bg)',
        borderColor: 'var(--rule-strong)',
      }}
    >
      <div className="mx-auto flex h-[44px] max-w-[1440px] items-center justify-between gap-4 px-4">
        {/* Left: plain classic title */}
        <button
          type="button"
          onClick={() => onTabChange('calculator')}
          className="shrink-0 cursor-pointer text-left focus:outline-none"
        >
          <span className="text-[19px] font-bold" style={{ color: 'var(--ink)' }}>
            Codex Iuris Canonici
          </span>
        </button>

        {/* Center: unmistakable interactive navigation tabs */}
        <nav className="flex h-full items-stretch gap-1" aria-label="Primary">
          {TABS.map((t) => {
            const active = activeTab === t.id
            return (
              <button
                key={t.id}
                type="button"
                onClick={() => onTabChange(t.id)}
                className="relative flex cursor-pointer items-center whitespace-nowrap px-2.5 text-[15px] hover:underline"
                style={{
                  color: active ? 'var(--accent)' : 'var(--ink)',
                  fontWeight: active ? 700 : 400,
                  backgroundColor: active ? 'var(--bg-inputs)' : 'transparent',
                }}
              >
                <span>{t.label}</span>
                {active && (
                  <span
                    className="absolute bottom-0 left-0 right-0 h-[2px]"
                    style={{ backgroundColor: 'var(--accent)' }}
                  />
                )}
              </button>
            )
          })}
        </nav>

        {/* Right: clear bordered search box + classic Dark button */}
        <div className="flex items-center gap-2.5">
          <form
            onSubmit={(e) => {
              e.preventDefault()
              onQuickSearchSubmit(quickQuery)
            }}
            className="hidden items-center gap-1 md:flex"
          >
            <input
              type="text"
              value={quickQuery}
              onChange={(e) => onQuickQueryChange(e.target.value)}
              placeholder="Search canon / id (/)"
              className="acad-input font-mono-code w-[225px]"
            />
          </form>

          <button type="button" onClick={onToggleDark} className="btn-90s">
            {darkMode ? 'Light' : 'Dark'}
          </button>
        </div>
      </div>
    </header>
  )
}
