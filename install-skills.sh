#!/bin/sh
# Symlink skills/ into user-level agent skill directories.
# Usage: ./install-skills.sh [target_dir ...]
# Defaults to ~/.agents/skills, ~/.claude/skills, and ~/.gemini/antigravity/skills.
set -eu

REPO_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
SKILLS_DIR="$REPO_DIR/skills"

if [ "$#" -gt 0 ]; then
    TARGETS="$*"
else
    TARGETS="$HOME/.agents/skills $HOME/.claude/skills $HOME/.gemini/antigravity/skills"
fi

for target in $TARGETS; do
    mkdir -p "$target"
    for skill in "$SKILLS_DIR"/*; do
        [ -f "$skill/SKILL.md" ] || continue
        name="$(basename "$skill")"
        ln -sfn "$skill" "$target/$name"
    done
    echo "Linked skills into $target"
done
