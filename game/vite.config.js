import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'
import { readFileSync, existsSync } from 'fs'
import { resolve } from 'path'

/**
 * Vite plugin: compile .ink files to JSON using inkjs Compiler on import.
 * Watches the .ink source file and triggers a full-reload on save.
 */
function inkPlugin() {
  return {
    name: 'vite-plugin-ink',
    enforce: 'pre',

    resolveId(id) {
      // Handle import of 'story/main.ink.json' — route to the .ink source
      if (id.endsWith('.ink.json')) {
        const inkPath = id.replace(/\.json$/, '')
        return '\0ink:' + inkPath
      }
    },

    async load(id) {
      if (!id.startsWith('\0ink:')) return

      const inkPath = id.slice('\0ink:'.length)
      const absInkPath = resolve(process.cwd(), inkPath.replace(/^\//, ''))

      // Add the .ink file as a watch dependency
      this.addWatchFile(absInkPath)

      if (!existsSync(absInkPath)) {
        this.error(`Ink source not found: ${absInkPath}`)
      }

      const inkSource = readFileSync(absInkPath, 'utf-8')

      try {
        const { Compiler } = await import('inkjs/compiler')
        const story = new Compiler(inkSource).Compile()
        const json = story.ToJson()
        return `export default ${json}`
      } catch (err) {
        this.error(`Ink compile error in ${absInkPath}:\n${err.message ?? err}`)
      }
    },
  }
}

export default defineConfig({
  plugins: [inkPlugin(), react()],
  server: {
    port: 5173,
  },
})
