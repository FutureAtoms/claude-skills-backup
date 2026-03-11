#!/bin/bash
# Restore Claude Code skills and commands to a new machine
# Usage: ./restore.sh

set -e

CLAUDE_DIR="$HOME/.claude"
SKILLS_DIR="$CLAUDE_DIR/skills"
COMMANDS_DIR="$CLAUDE_DIR/commands"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "Restoring Claude Code skills and commands..."

# Create directories if they don't exist
mkdir -p "$SKILLS_DIR"
mkdir -p "$COMMANDS_DIR"

# Copy skills (each subdirectory with a SKILL.md)
SKILL_COUNT=0
for dir in "$SCRIPT_DIR"/*/; do
    dirname=$(basename "$dir")
    # Skip non-skill directories
    if [ "$dirname" = "commands" ] || [ "$dirname" = ".git" ]; then
        continue
    fi
    if [ -f "$dir/SKILL.md" ]; then
        cp -r "$dir" "$SKILLS_DIR/$dirname"
        SKILL_COUNT=$((SKILL_COUNT + 1))
    fi
done

# Copy commands
CMD_COUNT=0
if [ -d "$SCRIPT_DIR/commands" ]; then
    for file in "$SCRIPT_DIR/commands/"*.md; do
        if [ -f "$file" ]; then
            cp "$file" "$COMMANDS_DIR/"
            CMD_COUNT=$((CMD_COUNT + 1))
        fi
    done
fi

echo "Restored $SKILL_COUNT skills to $SKILLS_DIR"
echo "Restored $CMD_COUNT commands to $COMMANDS_DIR"
echo "Done! Skills are now available in Claude Code."
