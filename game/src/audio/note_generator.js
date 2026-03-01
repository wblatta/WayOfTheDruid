/**
 * note_generator.js — NoteGenerator ported to Web Audio API
 *
 * Mirrors the logic in src/audio/note_generator.gd:
 *   - Procedural tone generation (no sample files needed)
 *   - Strain-based tonal colour (Geantrai / Goltrai / Suantrai / Blight)
 *   - Additive synthesis with harmonics + ADSR envelope
 *   - Ambient drone layer for environmental audio
 *
 * Usage:
 *   import { NoteGenerator } from './note_generator.js'
 *   const gen = new NoteGenerator()
 *   gen.playNote('D', 4, 'geantrai')   // play D4 in Geantrai timbre
 *   gen.playPhrase(['D4','E4','G4'], 'geantrai')
 *   gen.startAmbient('suantrai')
 *   gen.stopAmbient()
 */

// ── Scale definitions (intervals in semitones from root) ──────────────────────

const SCALES = {
  geantrai: [0, 2, 4, 7, 9],           // pentatonic major (joyful)
  goltrai:  [0, 2, 3, 5, 7, 8, 10],    // natural minor (sorrowful)
  suantrai: [0, 2, 3, 7, 8],           // suspended/modal (threshold)
  blight:   [0, 1, 6, 11],             // dissonant (chromatic fragments)
}

// ── Harmonic profiles per strain ──────────────────────────────────────────────
// Each entry: [harmonic_multiple, amplitude_weight]

const HARMONICS = {
  geantrai: [[1, 1.0], [2, 0.4], [3, 0.2], [4, 0.1]],     // bright, flute-like
  goltrai:  [[1, 1.0], [2, 0.6], [3, 0.3], [5, 0.15]],    // fuller, strings
  suantrai: [[1, 1.0], [1.5, 0.3], [2, 0.2], [3, 0.05]],  // detuned, bells
  blight:   [[1, 1.0], [2.8, 0.5], [4.2, 0.3]],           // inharmonic, eerie
}

// Note name → MIDI number (middle C = C4 = 60)
const NOTE_TO_MIDI = {
  C: 0, 'C#': 1, Db: 1, D: 2, 'D#': 3, Eb: 3,
  E: 4, F: 5, 'F#': 6, Gb: 6, G: 7, 'G#': 8,
  Ab: 8, A: 9, 'A#': 10, Bb: 10, B: 11,
}

function midiToHz(midi) {
  return 440 * Math.pow(2, (midi - 69) / 12)
}

function parseNote(noteStr) {
  // Accepts "D4", "Eb3", "G#5", etc.
  const m = noteStr.match(/^([A-Ga-g][b#]?)(\d)$/)
  if (!m) return null
  const [, name, octave] = m
  const base = NOTE_TO_MIDI[name.charAt(0).toUpperCase() + name.slice(1)]
  if (base === undefined) return null
  return (parseInt(octave) + 1) * 12 + base
}

export class NoteGenerator {
  constructor() {
    this._ctx = null
    this._masterGain = null
    this._ambientNodes = []
  }

  _ensureContext() {
    if (this._ctx) return
    this._ctx = new (window.AudioContext || window.webkitAudioContext)()
    this._masterGain = this._ctx.createGain()
    this._masterGain.gain.value = 0.6
    this._masterGain.connect(this._ctx.destination)
  }

  /** Resume AudioContext (must be called after a user gesture). */
  resume() {
    this._ensureContext()
    if (this._ctx.state === 'suspended') this._ctx.resume()
  }

  /**
   * Play a single note.
   * @param {string} note    — note name, e.g. "D", "Eb"
   * @param {number} octave  — octave number (4 = middle)
   * @param {string} strain  — tonal family
   * @param {number} duration — note duration in seconds (default 0.8)
   * @param {number} velocity — 0–1 (default 0.7)
   */
  playNote(note, octave, strain = 'geantrai', duration = 0.8, velocity = 0.7) {
    this._ensureContext()
    const midi = NOTE_TO_MIDI[note]
    if (midi === undefined) return
    const freq = midiToHz((octave + 1) * 12 + midi)
    this._synthesise(freq, strain, duration, velocity)
  }

  /**
   * Play a note by MIDI note string ("D4", "Eb3").
   */
  playNoteStr(noteStr, strain = 'geantrai', duration = 0.8, velocity = 0.7) {
    this._ensureContext()
    const midi = parseNote(noteStr)
    if (midi === null) return
    this._synthesise(midiToHz(midi), strain, duration, velocity)
  }

  /**
   * Play a sequence of note strings with a gap between them.
   * @param {string[]} notes
   * @param {string} strain
   * @param {number} noteDuration
   * @param {number} gapSeconds
   */
  async playPhrase(notes, strain = 'geantrai', noteDuration = 0.6, gapSeconds = 0.15) {
    this.resume()
    for (const n of notes) {
      this.playNoteStr(n, strain, noteDuration)
      await new Promise((r) => setTimeout(r, (noteDuration + gapSeconds) * 1000))
    }
  }

  // ── Internal synthesis ──────────────────────────────────────────────────────

  _synthesise(freq, strain, duration, velocity) {
    const ctx = this._ctx
    const now = ctx.currentTime
    const harmonics = HARMONICS[strain] ?? HARMONICS.geantrai

    // ADSR
    const attack = 0.04
    const decay = 0.1
    const sustain = velocity * 0.7
    const release = duration * 0.4

    const noteGain = ctx.createGain()
    noteGain.gain.setValueAtTime(0, now)
    noteGain.gain.linearRampToValueAtTime(velocity, now + attack)
    noteGain.gain.linearRampToValueAtTime(sustain, now + attack + decay)
    noteGain.gain.setValueAtTime(sustain, now + duration)
    noteGain.gain.linearRampToValueAtTime(0, now + duration + release)
    noteGain.connect(this._masterGain)

    for (const [harmonic, weight] of harmonics) {
      const osc = ctx.createOscillator()
      osc.type = strain === 'blight' ? 'sawtooth' : 'sine'
      osc.frequency.value = freq * harmonic

      // Slight detuning for warmth
      if (harmonic > 1) {
        osc.detune.value = (Math.random() - 0.5) * 8
      }

      const hGain = ctx.createGain()
      hGain.gain.value = weight * 0.25

      osc.connect(hGain)
      hGain.connect(noteGain)
      osc.start(now)
      osc.stop(now + duration + release + 0.05)
    }
  }

  // ── Ambient drone ───────────────────────────────────────────────────────────

  /**
   * Start a continuous ambient drone appropriate for the given strain.
   * @param {string} strain
   * @param {number} rootHz — root frequency (default: D2 ≈ 73.4 Hz)
   */
  startAmbient(strain = 'geantrai', rootHz = 73.416) {
    this._ensureContext()
    this.stopAmbient()

    const ctx = this._ctx
    const now = ctx.currentTime

    const droneDefs = {
      geantrai: [1, 1.5, 2, 3],           // major-ish stack
      goltrai:  [1, 1.5, 1.78, 2.67],     // minor-ish
      suantrai: [1, 1.33, 2, 2.67],       // sus4-ish
      blight:   [1, 1.41, 2.24, 3.17],    // tritone-heavy
    }

    const intervals = droneDefs[strain] ?? droneDefs.geantrai
    const masterVolume = 0.08

    const droneGain = ctx.createGain()
    droneGain.gain.setValueAtTime(0, now)
    droneGain.gain.linearRampToValueAtTime(masterVolume, now + 2.0)
    droneGain.connect(this._masterGain)

    for (const ratio of intervals) {
      const osc = ctx.createOscillator()
      osc.type = 'sine'
      osc.frequency.value = rootHz * ratio
      osc.detune.value = (Math.random() - 0.5) * 6

      // Gentle LFO tremolo
      const lfo = ctx.createOscillator()
      const lfoGain = ctx.createGain()
      lfo.frequency.value = 0.07 + Math.random() * 0.05
      lfoGain.gain.value = 0.01

      lfo.connect(lfoGain)
      lfoGain.connect(osc.detune)

      osc.connect(droneGain)
      osc.start(now)
      lfo.start(now)

      this._ambientNodes.push(osc, lfo)
    }

    this._ambientNodes.push(droneGain)
  }

  /** Fade out and stop ambient drone. */
  stopAmbient(fadeDuration = 1.5) {
    if (!this._ctx || !this._ambientNodes.length) return

    const ctx = this._ctx
    const now = ctx.currentTime

    // Find the droneGain (last node pushed)
    const droneGain = this._ambientNodes[this._ambientNodes.length - 1]
    if (droneGain?.gain) {
      droneGain.gain.setValueAtTime(droneGain.gain.value, now)
      droneGain.gain.linearRampToValueAtTime(0, now + fadeDuration)
    }

    const nodes = this._ambientNodes.splice(0)
    setTimeout(() => {
      for (const n of nodes) {
        try { n.stop?.() } catch { /* already stopped */ }
        try { n.disconnect?.() } catch { /* already disconnected */ }
      }
    }, (fadeDuration + 0.1) * 1000)
  }

  /** Set master volume. @param {number} vol — 0–1 */
  setVolume(vol) {
    if (this._masterGain) this._masterGain.gain.value = Math.max(0, Math.min(1, vol))
  }

  /** Generate a scale fragment for a given strain (for music puzzle UI). */
  getScaleNotes(strain, rootMidi = 62, count = 5) {
    const intervals = SCALES[strain] ?? SCALES.geantrai
    return intervals.slice(0, count).map((interval) => ({
      midi: rootMidi + interval,
      hz: midiToHz(rootMidi + interval),
    }))
  }
}

// Singleton instance for app-wide use
export const noteGenerator = new NoteGenerator()
