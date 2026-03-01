import { useState, useEffect, useCallback, useRef } from 'react'
import {
  initStory,
  continueStory,
  makeChoice,
  saveGame,
  loadGame,
  hasSave,
  getAllVariables,
} from './engine/story.js'
import SceneViewer from './components/SceneViewer.jsx'
import NarrativeText from './components/NarrativeText.jsx'
import ChoicePanel from './components/ChoicePanel.jsx'
import StatusBar from './components/StatusBar.jsx'
import MusicInterface from './components/MusicInterface.jsx'

// Compiled Ink story — the inkPlugin in vite.config.js compiles this on-the-fly
import storyJson from '../story/main.ink.json'

const DEBUG = import.meta.env.DEV

export default function App() {
  const [scene, setScene] = useState(null) // { paragraphs, tags, choices }
  const [debug, setDebug] = useState(false)
  const [inkVars, setInkVars] = useState({})

  const refreshScene = useCallback((result) => {
    setScene(result)
    if (DEBUG) setInkVars(getAllVariables())
  }, [])

  // Guard against React StrictMode's double-invocation of effects
  const storyInitialized = useRef(false)

  useEffect(() => {
    if (storyInitialized.current) return
    storyInitialized.current = true

    initStory(storyJson)

    // Try to resume a saved game; otherwise start fresh
    const resumed = hasSave() && loadGame()
    const result = continueStory()
    refreshScene(result)
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [])

  function handleChoice(index) {
    try {
      const result = makeChoice(index)
      saveGame()
      refreshScene(result)
    } catch (e) {
      console.error('[handleChoice] Story error:', e)
    }
  }

  if (!scene) {
    return (
      <div style={styles.loading}>
        <p>Loading story…</p>
      </div>
    )
  }

  const { paragraphs, tags, choices } = scene
  const imageName = tags.image ?? null
  const strain = tags.strain ?? null

  return (
    <div style={styles.root}>
      <SceneViewer imageName={imageName} strain={strain} />

      <div style={styles.overlay}>
        <StatusBar />

        <div style={styles.content}>
          <NarrativeText paragraphs={paragraphs} />
          <ChoicePanel choices={choices} onChoose={handleChoice} />
        </div>

        <MusicInterface musicTag={tags.music ?? null} />
      </div>

      {DEBUG && (
        <>
          <button
            style={styles.debugToggle}
            onClick={() => setDebug((v) => !v)}
          >
            {debug ? 'Hide' : 'Debug'}
          </button>
          {debug && (
            <pre style={styles.debugPanel}>
              {JSON.stringify(inkVars, null, 2)}
            </pre>
          )}
        </>
      )}
    </div>
  )
}

const styles = {
  root: {
    position: 'relative',
    width: '100vw',
    height: '100vh',
    overflow: 'hidden',
  },
  loading: {
    display: 'flex',
    alignItems: 'center',
    justifyContent: 'center',
    height: '100vh',
    fontSize: '1.2rem',
    color: '#e8dcc8',
  },
  overlay: {
    position: 'absolute',
    inset: 0,
    display: 'flex',
    flexDirection: 'column',
    justifyContent: 'flex-end',
    background:
      'linear-gradient(to bottom, transparent 0%, transparent 40%, rgba(8,5,2,0.85) 70%, rgba(8,5,2,0.97) 100%)',
  },
  content: {
    padding: '0 clamp(1rem, 5vw, 4rem)',
    maxWidth: '860px',
    margin: '0 auto',
    width: '100%',
  },
  debugToggle: {
    position: 'fixed',
    top: '0.5rem',
    right: '0.5rem',
    zIndex: 9999,
    padding: '0.25rem 0.5rem',
    fontSize: '0.7rem',
    background: 'rgba(0,0,0,0.7)',
    color: '#0f0',
    border: '1px solid #0f0',
    cursor: 'pointer',
    fontFamily: 'monospace',
  },
  debugPanel: {
    position: 'fixed',
    top: '2rem',
    right: '0.5rem',
    zIndex: 9998,
    maxWidth: '320px',
    maxHeight: '50vh',
    overflow: 'auto',
    background: 'rgba(0,0,0,0.85)',
    color: '#0f0',
    fontSize: '0.65rem',
    fontFamily: 'monospace',
    padding: '0.5rem',
    border: '1px solid #0f0',
  },
}
