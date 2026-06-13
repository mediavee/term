#!/usr/bin/env sh
# Symlink the term CLI onto PATH and the Claude Code skill into place.
set -e

DIR=$(cd "$(dirname "$0")" && pwd)
BIN="${BIN_DIR:-$HOME/.local/bin}"

mkdir -p "$BIN"
ln -sf "$DIR/term" "$BIN/term"
echo "installed: $BIN/term"

if [ -d "$HOME/.claude" ]; then
  mkdir -p "$HOME/.claude/skills"
  rm -rf "$HOME/.claude/skills/term"
  ln -s "$DIR/skill" "$HOME/.claude/skills/term"
  echo "installed: ~/.claude/skills/term -> $DIR/skill"
fi

case ":$PATH:" in
  *":$BIN:"*) ;;
  *) echo "note: add $BIN to your PATH" ;;
esac
