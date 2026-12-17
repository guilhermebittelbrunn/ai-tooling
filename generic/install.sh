#!/usr/bin/env bash
# Instala o pipeline genérico de agentes num repositório.
# Uso: bash generic/install.sh <caminho do checkout>
# Nunca sobrescreve um arquivo que já existe. Depois, rode /adapt-pipeline no repositório.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
TARGET="$(cd "${1:?informe o caminho do checkout}" && pwd)"

copy_tree() {
  local from="$1" to="$2"
  [ -d "$from" ] || return 0
  (cd "$from" && find . -type f ! -name .gitkeep) | while IFS= read -r f; do
    if [ ! -e "$to/$f" ]; then mkdir -p "$to/$(dirname "$f")"; cp -p "$from/$f" "$to/$f"; fi
  done
}

copy_tree "$HERE/.claude" "$TARGET/.claude"
copy_tree "$HERE/.kanban" "$TARGET/.kanban"
copy_tree "$HERE/docs" "$TARGET/docs"
copy_tree "$HERE/specs" "$TARGET/specs"
copy_tree "$HERE/skills" "$TARGET/.claude/skills"
[ -e "$TARGET/.claude/skills-lock.json" ] || cp "$HERE/skills-lock.json" "$TARGET/.claude/skills-lock.json"

if ! grep -qs "^## Pipeline de agentes" "$TARGET/CLAUDE.md"; then
  { [ -s "$TARGET/CLAUDE.md" ] && printf '\n'; cat "$HERE/CLAUDE.pipeline.md"; } >> "$TARGET/CLAUDE.md"
fi

python3 "$HERE/scripts/fetch-skills.py" "$HERE/skills-lock.json" "$TARGET/.claude/skills"
python3 "$TARGET/.claude/scripts/check-skill-refs.py" "$TARGET"
echo "pipeline genérico instalado em $TARGET. Próximo passo: /adapt-pipeline"
