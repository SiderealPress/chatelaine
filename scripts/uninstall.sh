#!/usr/bin/env bash
# ──────────────────────────────────────────────────────────────────────────────
# Lobster Skin Uninstaller
#
# Usage: ./scripts/uninstall.sh [--lobster-root /path/to/lobster]
#
# Removes the Chatelaine skin from a Lobster instance, restoring any
# backed-up files to their original state.
# ──────────────────────────────────────────────────────────────────────────────

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKIN_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
SKIN_NAME="chatelaine"

LOBSTER_ROOT="${LOBSTER_ROOT:-$HOME/lobster}"

while [[ $# -gt 0 ]]; do
  case $1 in
    --lobster-root)
      LOBSTER_ROOT="$2"
      shift 2
      ;;
    --help|-h)
      echo "Usage: $0 [--lobster-root /path/to/lobster]"
      echo ""
      echo "Uninstall the Chatelaine skin from a Lobster instance."
      exit 0
      ;;
    *)
      echo "Unknown option: $1"
      exit 1
      ;;
  esac
done

SKINS_DIR="$LOBSTER_ROOT/.skins"
BACKUP_DIR="$SKINS_DIR/backups/$SKIN_NAME"
SKIN_DATA_DIR="$LOBSTER_ROOT/skins/$SKIN_NAME"

echo "=== Lobster Skin Uninstaller ==="
echo ""
echo "Skin:    $SKIN_NAME"
echo "Target:  $LOBSTER_ROOT"
echo ""

# ─── Restore CLAUDE.md ───────────────────────────────────────────────────────

echo "Restoring CLAUDE.md..."

CLAUDE_MD="$LOBSTER_ROOT/CLAUDE.md"
if [[ -f "$CLAUDE_MD" ]]; then
  # Remove the skin-appended section
  if grep -q "<!-- BEGIN SKIN: $SKIN_NAME -->" "$CLAUDE_MD" 2>/dev/null; then
    sed -i "/<!-- BEGIN SKIN: $SKIN_NAME -->/,/<!-- END SKIN: $SKIN_NAME -->/d" "$CLAUDE_MD"
    echo "  Removed skin context from CLAUDE.md"
  fi
fi

# If we have a backup of the original, restore it
if [[ -f "$BACKUP_DIR/CLAUDE.md" ]]; then
  cp "$BACKUP_DIR/CLAUDE.md" "$CLAUDE_MD"
  echo "  Restored CLAUDE.md from backup"
fi

# ─── Remove SOUL.md ──────────────────────────────────────────────────────────

echo "Removing SOUL.md..."
if [[ -f "$LOBSTER_ROOT/SOUL.md" ]]; then
  rm "$LOBSTER_ROOT/SOUL.md"
  echo "  Removed SOUL.md"
fi

# ─── Remove Skin Data Directory ──────────────────────────────────────────────

echo "Removing skin data..."
if [[ -d "$SKIN_DATA_DIR" ]]; then
  rm -rf "$SKIN_DATA_DIR"
  echo "  Removed $SKIN_DATA_DIR"
fi

# ─── Clean Up Registry ───────────────────────────────────────────────────────

echo "Cleaning up registry..."
if [[ -f "$SKINS_DIR/$SKIN_NAME.json" ]]; then
  rm "$SKINS_DIR/$SKIN_NAME.json"
  echo "  Removed registry entry"
fi

# ─── Remove Backups ──────────────────────────────────────────────────────────

echo "Removing backups..."
if [[ -d "$BACKUP_DIR" ]]; then
  rm -rf "$BACKUP_DIR"
  echo "  Removed backup directory"
fi

# ─── Clean Up Empty Directories ──────────────────────────────────────────────

rmdir "$LOBSTER_ROOT/skins" 2>/dev/null || true
rmdir "$SKINS_DIR/backups" 2>/dev/null || true
rmdir "$SKINS_DIR" 2>/dev/null || true

echo ""
echo "=== Uninstallation Complete ==="
echo ""
echo "The $SKIN_NAME skin has been removed. Your Lobster instance is back to its base configuration."
