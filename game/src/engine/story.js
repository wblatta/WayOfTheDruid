/**
 * story.js — inkjs wrapper
 * Loads, advances, and persists the Ink story state.
 */
import { Story } from 'inkjs'

const SAVE_KEY = 'sli_an_drui_save'
const SAVE_VERSION = 2   // bump when story structure changes to invalidate old saves

let _story = null

/**
 * Load and initialise the Ink story from compiled JSON.
 * @param {object} inkJson — compiled story JSON (imported via Vite)
 */
export function initStory(inkJson) {
  // JSON.stringify ensures inkjs gets a fresh object — it mutates the input
  _story = new Story(JSON.stringify(inkJson))

  // Bind external functions the Ink story can call
  _story.BindExternalFunction('debug_log', (msg) => {
    console.debug('[Ink]', msg)
  })
}

/** Return the live Story instance (for direct variable reads, etc.). */
export function getStory() {
  return _story
}

/**
 * Advance the story and collect all text + tags until the next choice point.
 * Returns { paragraphs: string[], tags: object, choices: string[] }
 */
export function continueStory() {
  if (!_story) throw new Error('Story not initialised')

  const paragraphs = []
  const tags = {}

  while (_story.canContinue) {
    const text = _story.Continue().trim()
    if (text) paragraphs.push(text)

    // Parse tags like: # image: clearing_morning  # music: ambient_forest
    for (const tag of (_story.currentTags ?? [])) {
      const [key, ...rest] = tag.split(':')
      tags[key.trim()] = rest.join(':').trim()
    }
  }

  const choices = _story.currentChoices.map((c) => ({
    index: c.index,
    text: c.text,
  }))

  return { paragraphs, tags, choices }
}

/**
 * Choose the option at the given index and advance the story.
 */
export function makeChoice(index) {
  if (!_story) throw new Error('Story not initialised')
  _story.ChooseChoiceIndex(index)
  return continueStory()
}

// ── Save / Load ───────────────────────────────────────────────────────────────

export function saveGame() {
  if (!_story) return
  const payload = JSON.stringify({ v: SAVE_VERSION, state: _story.state.ToJson() })
  localStorage.setItem(SAVE_KEY, payload)
}

export function loadGame() {
  if (!_story) return false
  const raw = localStorage.getItem(SAVE_KEY)
  if (!raw) return false
  try {
    const payload = JSON.parse(raw)
    if (payload.v !== SAVE_VERSION) {
      console.warn('[story] Save version mismatch — discarding old save')
      localStorage.removeItem(SAVE_KEY)
      return false
    }
    _story.state.LoadJson(payload.state)
    return true
  } catch (e) {
    console.error('[story] Failed to load save — discarding:', e)
    localStorage.removeItem(SAVE_KEY)
    return false
  }
}

export function hasSave() {
  return Boolean(localStorage.getItem(SAVE_KEY))
}

export function deleteSave() {
  localStorage.removeItem(SAVE_KEY)
}

// ── Variable helpers ──────────────────────────────────────────────────────────

export function getVariable(name) {
  return _story?.variablesState[name] ?? null
}

export function setVariable(name, value) {
  if (_story) _story.variablesState[name] = value
}

/**
 * Snapshot of all Ink variables (for the debug overlay).
 */
export function getAllVariables() {
  if (!_story) return {}
  const vars = {}
  // inkjs exposes variable names via the state's internal map
  try {
    const keys = [..._story.variablesState._globalVariables.keys()]
    for (const k of keys) {
      vars[k] = _story.variablesState[k]
    }
  } catch {
    // noop — internal API may differ between inkjs versions
  }
  return vars
}
