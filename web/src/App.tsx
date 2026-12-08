import { useState, useEffect } from 'react'
import canonRaw from './data/canonData.json'
import type { CanonDataset, MainTab, CalculatorDomain } from './types/canon'
import { TopBar } from './components/TopBar'
import { CalculatorWorkbench } from './components/CalculatorWorkbench'
import { CatalogLookup } from './components/CatalogLookup'
import { DefectHunter } from './components/DefectHunter'
import { ReferenceIndex } from './components/ReferenceIndex'
import { CasesIndex } from './components/CasesIndex'
import { AuditManifest } from './components/AuditManifest'

const DATA = canonRaw as unknown as CanonDataset

export default function App() {
  const [activeTab, setActiveTab] = useState<MainTab>('calculator')
  const [calcDomain, setCalcDomain] = useState<CalculatorDomain>('matrimony')
  const [selectedModule, setSelectedModule] = useState<string>('ALL')
  const [searchQuery, setSearchQuery] = useState<string>('')
  const [quickQuery, setQuickQuery] = useState<string>('')
  const [focusTrigger, setFocusTrigger] = useState<number>(0)
  const [autoExpandName, setAutoExpandName] = useState<string | null>(null)
  const [darkMode, setDarkMode] = useState<boolean>(() => {
    try {
      return localStorage.getItem('cic-theme') === 'dark'
    } catch {
      return false
    }
  })

  useEffect(() => {
    document.documentElement.classList.toggle('dark', darkMode)
    try {
      localStorage.setItem('cic-theme', darkMode ? 'dark' : 'light')
    } catch {
      // ignore
    }
  }, [darkMode])

  // Keyboard shortcut `/` jumps to Index search
  useEffect(() => {
    const onKey = (e: KeyboardEvent) => {
      const tag = document.activeElement?.tagName
      if (e.key === '/' && tag !== 'INPUT' && tag !== 'TEXTAREA' && tag !== 'SELECT') {
        e.preventDefault()
        setActiveTab('index')
        setFocusTrigger((n) => n + 1)
      }
    }
    window.addEventListener('keydown', onKey)
    return () => window.removeEventListener('keydown', onKey)
  }, [])

  const handleJumpToTheorem = (theoremName: string, moduleName?: string) => {
    setSelectedModule(moduleName ?? 'ALL')
    setSearchQuery(theoremName)
    setQuickQuery(theoremName)
    setAutoExpandName(theoremName)
    setActiveTab('index')
    window.scrollTo({ top: 0 })
  }

  const handleQuickSearchSubmit = (q: string) => {
    setSelectedModule('ALL')
    setSearchQuery(q)
    setAutoExpandName(null)
    setActiveTab('index')
    setFocusTrigger((n) => n + 1)
  }

  const handleOpenModule = (mod: string) => {
    setSelectedModule(mod)
    setSearchQuery('')
    setAutoExpandName(null)
    setActiveTab('index')
    window.scrollTo({ top: 0 })
  }

  const handleSearchCanon = (canonNum: number) => {
    const q = String(canonNum)
    setSelectedModule('ALL')
    setSearchQuery(q)
    setQuickQuery(q)
    setAutoExpandName(null)
    setActiveTab('index')
    window.scrollTo({ top: 0 })
  }

  return (
    <div className="min-h-screen" style={{ backgroundColor: 'var(--bg)', color: 'var(--ink)' }}>
      <TopBar
        activeTab={activeTab}
        onTabChange={(t) => {
          setActiveTab(t)
          window.scrollTo({ top: 0 })
        }}
        darkMode={darkMode}
        onToggleDark={() => setDarkMode((d) => !d)}
        quickQuery={quickQuery}
        onQuickQueryChange={setQuickQuery}
        onQuickSearchSubmit={handleQuickSearchSubmit}
      />

      <main>
        {activeTab === 'calculator' && (
          <CalculatorWorkbench
            domain={calcDomain}
            onDomainChange={setCalcDomain}
            onJumpToTheorem={handleJumpToTheorem}
          />
        )}

        {activeTab === 'canons' && (
          <CatalogLookup
            data={DATA}
            onOpenModule={handleOpenModule}
            onSearchCanon={handleSearchCanon}
            onJumpToTheorem={handleJumpToTheorem}
          />
        )}

        {activeTab === 'analysis' && (
          <DefectHunter data={DATA} onJumpToTheorem={handleJumpToTheorem} />
        )}

        {activeTab === 'index' && (
          <ReferenceIndex
            data={DATA}
            selectedModule={selectedModule}
            onSelectModule={(m) => {
              setSelectedModule(m)
              setAutoExpandName(null)
            }}
            searchQuery={searchQuery}
            onSearchChange={(q) => {
              setSearchQuery(q)
              setQuickQuery(q)
              setAutoExpandName(null)
            }}
            focusTrigger={focusTrigger}
            autoExpandName={autoExpandName}
          />
        )}

        {activeTab === 'cases' && (
          <CasesIndex data={DATA} onJumpToTheorem={handleJumpToTheorem} />
        )}

        {activeTab === 'audit' && (
          <AuditManifest data={DATA} onOpenModule={handleOpenModule} />
        )}
      </main>
    </div>
  )
}
