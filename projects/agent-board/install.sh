#!/usr/bin/env bash
# Instala o pipeline do agent-board (versão que conhece a stack dele) num checkout.
# Uso: bash projects/agent-board/install.sh <caminho do checkout do agent-board>
# Nunca sobrescreve um arquivo que já existe.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
TARGET="$(cd "${1:?informe o caminho do checkout do agent-board}" && pwd)"
GEN="$HERE/../../generic"

copy_tree() {
  local from="$1" to="$2"
  [ -d "$from" ] || return 0
  (cd "$from" && find . -type f) | while IFS= read -r f; do
    if [ ! -e "$to/$f" ]; then mkdir -p "$to/$(dirname "$f")"; cp -p "$from/$f" "$to/$f"; fi
  done
}

copy_tree "$HERE/.claude" "$TARGET/.claude"
copy_tree "$HERE/docs" "$TARGET/docs"
python3 "$GEN/scripts/fetch-skills.py" "$GEN/skills-lock.json" "$TARGET/.claude/skills"
python3 "$GEN/.claude/scripts/check-skill-refs.py" "$TARGET"
echo "pipeline do agent-board instalado em $TARGET"
