#!/usr/bin/env sh
# Install the term skill into each detected agent (Claude Code, Codex).
# Non-invasive: nothing is put on PATH unless you pass --cli.
set -eu

RAW="https://raw.githubusercontent.com/mediavee/term/main"
HERE=$(cd "$(dirname "$0")" 2>/dev/null && pwd || true)
WITH_CLI=0
[ "${1:-}" = "--cli" ] && WITH_CLI=1

command -v tmux >/dev/null 2>&1 || echo "warning: tmux not found (brew install tmux / apt install tmux)"

# fetch <repo-relative-path> <dest>: copy from local checkout, else download.
fetch() {
  if [ -n "$HERE" ] && [ -f "$HERE/$1" ]; then cp "$HERE/$1" "$2"
  else curl -fsSL "$RAW/$1" -o "$2"; fi
}

install_into() {
  dest="$1/term"
  mkdir -p "$dest/scripts"
  fetch "SKILL.md" "$dest/SKILL.md"
  fetch "scripts/term" "$dest/scripts/term"
  chmod +x "$dest/scripts/term"
  echo "installed: $dest"
}

n=0
[ -d "$HOME/.claude" ] && { install_into "$HOME/.claude/skills"; n=$((n + 1)); }
[ -d "$HOME/.codex" ]  && { install_into "$HOME/.codex/skills";  n=$((n + 1)); }
[ "$n" -eq 0 ] && install_into "$HOME/.claude/skills"

if [ "$WITH_CLI" -eq 1 ]; then
  bin="$HOME/.local/bin"; mkdir -p "$bin"
  fetch "scripts/term" "$bin/term"; chmod +x "$bin/term"
  echo "installed CLI: $bin/term"
  case ":$PATH:" in *":$bin:"*) ;; *) echo "note: add $bin to your PATH" ;; esac
fi
