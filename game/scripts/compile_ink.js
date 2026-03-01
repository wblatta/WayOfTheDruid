/**
 * compile_ink.js — compiles story/main.ink -> story/main.ink.json
 * Uses the inkjs compiler package.
 *
 * Usage:
 *   node scripts/compile_ink.js
 *   node scripts/compile_ink.js --watch
 *
 * Install dependencies first:
 *   npm install   (in game/)
 */

import { readFileSync, writeFileSync, watchFile } from 'fs'
import { resolve, dirname } from 'path'
import { fileURLToPath } from 'url'

const __dir = dirname(fileURLToPath(import.meta.url))
const storyDir = resolve(__dir, '..', 'story')
const inkSrc = resolve(storyDir, 'main.ink')
const inkOut = resolve(storyDir, 'main.ink.json')

async function compile() {
  // inkjs v2 ships a Compiler class
  let Compiler
  try {
    ;({ Compiler } = await import('inkjs/compiler/Compiler'))
  } catch {
    console.error(
      '[ink] inkjs compiler not found. Run: npm install  (in game/)',
    )
    process.exit(1)
  }

  const src = readFileSync(inkSrc, 'utf8')
  try {
    const story = new Compiler(src).Compile()
    const json = story.ToJson()
    writeFileSync(inkOut, json, 'utf8')
    console.log(`[ink] Compiled ${inkSrc} -> ${inkOut}`)
  } catch (err) {
    console.error('[ink] Compile error:', err.message ?? err)
    process.exit(1)
  }
}

const watchMode = process.argv.includes('--watch')

compile()

if (watchMode) {
  console.log('[ink] Watching for changes…')
  watchFile(inkSrc, { interval: 500 }, async () => {
    console.log('[ink] Change detected, recompiling…')
    await compile()
  })
}
