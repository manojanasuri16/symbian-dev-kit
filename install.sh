#!/bin/sh
# Installs the symbian-dev skill for Claude Code (user-wide). Other agents: they read AGENTS.md.
set -e
D=${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}
mkdir -p "$D"
rm -rf "$D/symbian-dev"
cp -r "$(dirname "$0")/skills/symbian-dev" "$D/symbian-dev"
echo "installed skill to $D/symbian-dev"
