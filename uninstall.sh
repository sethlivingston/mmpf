#!/bin/bash
set -euo pipefail

RUNTIME="${1:-both}"
case "$RUNTIME" in
  claude|copilot|both)
    ;;
  *)
    echo "Usage: $0 [claude|copilot|both]"
    echo ""
    echo "  claude   Remove from ~/.claude/skills only"
    echo "  copilot  Remove from ~/.copilot/skills only"
    echo "  both     Remove from both ~/.claude/skills and ~/.copilot/skills (default)"
    exit 1
    ;;
esac

uninstall_from_destination() {
  local dest_name="$1"
  local skills_dst="$2"

  if [ ! -d "$skills_dst" ]; then
    echo "  $dest_name: $skills_dst not found, skipping"
    return
  fi

  local removed=0
  while IFS= read -r skill_dir; do
    skill_name="$(basename "$skill_dir")"
    rm -rf "$skill_dir"
    echo "  Removed $skill_name from $dest_name"
    removed=$((removed + 1))
  done < <(find "$skills_dst" -maxdepth 1 -type d -name "mmpf-*" | sort)

  if [ "$removed" -eq 0 ]; then
    echo "  No MMPF skills found in $skills_dst"
  else
    echo "Done. $removed MMPF skills removed from $skills_dst"
  fi
}

echo "Uninstalling MMPF skills from runtime: $RUNTIME"
echo ""

case "$RUNTIME" in
  claude)
    uninstall_from_destination "Claude" "$HOME/.claude/skills"
    ;;
  copilot)
    uninstall_from_destination "Copilot" "$HOME/.copilot/skills"
    ;;
  both)
    uninstall_from_destination "Claude" "$HOME/.claude/skills"
    echo ""
    uninstall_from_destination "Copilot" "$HOME/.copilot/skills"
    ;;
esac
