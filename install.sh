#!/usr/bin/env bash
# install.sh — Set up dev-standards skills for Claude Code
#
# Usage:
#   git clone https://github.com/jonathanlarav/dev-standards.git ~/dev-standards
#   cd ~/dev-standards && ./install.sh
#
# What it does:
#   Creates symlinks from ~/.claude/skills/<skill> → <this-repo>/skills/<skill>
#   so Claude Code picks them up globally, and updates automatically on `git pull`.

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILLS_SOURCE="$REPO_DIR/skills"
CLAUDE_SKILLS_DIR="$HOME/.claude/skills"

echo "Installing dev-standards skills..."
echo "  Source: $SKILLS_SOURCE"
echo "  Target: $CLAUDE_SKILLS_DIR"
echo ""

mkdir -p "$CLAUDE_SKILLS_DIR"

for skill_dir in "$SKILLS_SOURCE"/*/; do
  skill_name="$(basename "$skill_dir")"
  target="$CLAUDE_SKILLS_DIR/$skill_name"

  if [ -L "$target" ]; then
    echo "  Updating: $skill_name"
    rm "$target"
  elif [ -d "$target" ]; then
    echo "  Skipping: $skill_name (exists as real directory, not a symlink — remove manually to replace)"
    continue
  else
    echo "  Linking:  $skill_name"
  fi

  ln -s "$skill_dir" "$target"
done

echo ""
echo "Done! Skills available in Claude Code:"
for skill_dir in "$SKILLS_SOURCE"/*/; do
  echo "  /$(basename "$skill_dir")"
done
echo ""
echo "To update skills: git pull (symlinks stay in sync automatically)"
