#!/usr/bin/env bash
# Uso: bash projects/comanda10/install.sh <caminho do checkout do comanda10>
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
TARGET="${1:?informe o caminho do checkout do comanda10}"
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
copy_tree "$GEN/skills" "$TARGET/.claude/skills"
# Skills de terceiros: baixadas da origem (não são redistribuídas neste repositório)
fetch_skill() {
  local name="$1" repo="$2" path="$3"
  [ -e "$TARGET/.claude/skills/$name/SKILL.md" ] && return 0
  mkdir -p "$TARGET/.claude/skills/$name"
  curl -fsSL "https://raw.githubusercontent.com/$repo/main/$path" -o "$TARGET/.claude/skills/$name/SKILL.md" \
    || { rm -rf "$TARGET/.claude/skills/$name"; echo "aviso: não consegui baixar a skill $name"; }
}
fetch_skill agent-browser vercel-labs/agent-browser skills/agent-browser/SKILL.md
fetch_skill caveman juliusbrussee/caveman skills/caveman/SKILL.md
fetch_skill using-superpowers obra/superpowers skills/using-superpowers/SKILL.md
echo "tooling do comanda10 instalado em $TARGET"
