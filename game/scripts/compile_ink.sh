#!/usr/bin/env bash
# Compile story/main.ink -> story/main.ink.json using inklecate
# Install inklecate: https://github.com/inkle/ink/releases
# Or via npm: npx inkjs-compiler (if available)
#
# Usage:
#   bash scripts/compile_ink.sh
#   bash scripts/compile_ink.sh --watch   (recompile on change — requires fswatch)

set -e

STORY_DIR="$(cd "$(dirname "$0")/.." && pwd)/story"
INK_SRC="$STORY_DIR/main.ink"
INK_OUT="$STORY_DIR/main.ink.json"

compile() {
  if command -v inklecate &>/dev/null; then
    inklecate -o "$INK_OUT" "$INK_SRC"
    echo "[ink] Compiled $INK_SRC -> $INK_OUT"
  elif command -v dotnet &>/dev/null && [ -f "$(which inklecate 2>/dev/null || true)" ]; then
    dotnet inklecate -o "$INK_OUT" "$INK_SRC"
  else
    # Fallback: use inkjs's built-in compiler via node
    node -e "
const { Compiler } = require('inkjs/compiler');
const fs = require('fs');
const src = fs.readFileSync('$INK_SRC', 'utf8');
const compiled = new Compiler(src).Compile();
fs.writeFileSync('$INK_OUT', compiled.ToJson());
console.log('[ink] Compiled via inkjs Compiler');
" 2>/dev/null || {
      echo "[ink] ERROR: no Ink compiler found."
      echo "  Install inklecate from https://github.com/inkle/ink/releases"
      echo "  or run: npm install -g inkjs  (provides inkjs-compiler)"
      exit 1
    }
  fi
}

compile

if [[ "$1" == "--watch" ]]; then
  echo "[ink] Watching for changes…"
  if command -v fswatch &>/dev/null; then
    fswatch -o "$INK_SRC" | xargs -n1 -I{} bash -c "compile && echo '[ink] Recompiled'"
  else
    echo "[ink] Install fswatch for watch mode: brew install fswatch"
  fi
fi
