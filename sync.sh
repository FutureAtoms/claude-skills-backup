#!/bin/bash
# Sync current machine's skills back to this repo for backup
# Usage: ./sync.sh

set -e

CLAUDE_DIR="$HOME/.claude"
SKILLS_DIR="$CLAUDE_DIR/skills"
COMMANDS_DIR="$CLAUDE_DIR/commands"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "Syncing Claude Code skills and commands to backup repo..."

# Sync skills
if [ -d "$SKILLS_DIR" ]; then
    for dir in "$SKILLS_DIR"/*/; do
        dirname=$(basename "$dir")
        if [ -f "$dir/SKILL.md" ]; then
            cp -r "$dir" "$SCRIPT_DIR/$dirname"
        fi
    done
fi

# Sync commands
if [ -d "$COMMANDS_DIR" ]; then
    mkdir -p "$SCRIPT_DIR/commands"
    for file in "$COMMANDS_DIR/"*.md; do
        if [ -f "$file" ]; then
            cp "$file" "$SCRIPT_DIR/commands/"
        fi
    done
fi

# Show what changed
cd "$SCRIPT_DIR"
echo ""
echo "Changes detected:"
git status --short
echo ""
echo "To commit and push: git add -A && git commit -m 'sync skills' && git push"
