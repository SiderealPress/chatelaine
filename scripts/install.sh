#!/usr/bin/env bash
# ──────────────────────────────────────────────────────────────────────────────
# Lobster Skin Installer
#
# Usage: ./scripts/install.sh [--lobster-root /path/to/lobster]
#
# Installs the Chatelaine skin onto a Lobster instance by overlaying each
# transformation layer. The installation is reversible via uninstall.sh.
# ──────────────────────────────────────────────────────────────────────────────

set -euo pipefail

# ─── Configuration ────────────────────────────────────────────────────────────

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKIN_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
SKIN_NAME="chatelaine"

# Default Lobster root — can be overridden with --lobster-root
LOBSTER_ROOT="${LOBSTER_ROOT:-$HOME/lobster}"

# Parse arguments
while [[ $# -gt 0 ]]; do
  case $1 in
    --lobster-root)
      LOBSTER_ROOT="$2"
      shift 2
      ;;
    --help|-h)
      echo "Usage: $0 [--lobster-root /path/to/lobster]"
      echo ""
      echo "Install the Chatelaine skin onto a Lobster instance."
      echo ""
      echo "Options:"
      echo "  --lobster-root PATH   Path to Lobster installation (default: ~/lobster)"
      exit 0
      ;;
    *)
      echo "Unknown option: $1"
      exit 1
      ;;
  esac
done

# ─── Paths ────────────────────────────────────────────────────────────────────

SKINS_DIR="$LOBSTER_ROOT/.skins"
REGISTRY="$SKINS_DIR/registry.json"
BACKUP_DIR="$SKINS_DIR/backups/$SKIN_NAME"
MANIFEST="$SKIN_ROOT/lobster-skin.json"

# ─── Validation ───────────────────────────────────────────────────────────────

echo "=== Lobster Skin Installer ==="
echo ""
echo "Skin:    $SKIN_NAME"
echo "Source:  $SKIN_ROOT"
echo "Target:  $LOBSTER_ROOT"
echo ""

if [[ ! -f "$MANIFEST" ]]; then
  echo "ERROR: Manifest not found at $MANIFEST"
  exit 1
fi

if [[ ! -d "$LOBSTER_ROOT" ]]; then
  echo "ERROR: Lobster installation not found at $LOBSTER_ROOT"
  echo "  Use --lobster-root to specify the correct path."
  exit 1
fi

# ─── Pre-Install ──────────────────────────────────────────────────────────────

echo "Running pre-install checks..."

if [[ -f "$SKIN_ROOT/scripts/pre-install.sh" ]]; then
  bash "$SKIN_ROOT/scripts/pre-install.sh" "$LOBSTER_ROOT"
fi

# ─── Setup ────────────────────────────────────────────────────────────────────

mkdir -p "$SKINS_DIR"
mkdir -p "$BACKUP_DIR"

INSTALLED_FILES=()

# Helper: back up a file before modifying it
backup_file() {
  local file="$1"
  if [[ -f "$file" ]]; then
    local rel="${file#$LOBSTER_ROOT/}"
    local backup_path="$BACKUP_DIR/$rel"
    mkdir -p "$(dirname "$backup_path")"
    cp "$file" "$backup_path"
    echo "  Backed up: $rel"
  fi
}

# Helper: copy a file and track it
install_file() {
  local src="$1"
  local dst="$2"
  mkdir -p "$(dirname "$dst")"
  cp "$src" "$dst"
  INSTALLED_FILES+=("$dst")
  echo "  Installed: ${dst#$LOBSTER_ROOT/}"
}

# ─── Layer 1: Identity ───────────────────────────────────────────────────────

echo ""
echo "Layer 1: Identity"

# Install SOUL.md
install_file "$SKIN_ROOT/skin/identity/SOUL.md" "$LOBSTER_ROOT/SOUL.md"

# Append skin-specific context to CLAUDE.md
if [[ -f "$SKIN_ROOT/skin/identity/CLAUDE_APPEND.md" ]]; then
  CLAUDE_MD="$LOBSTER_ROOT/CLAUDE.md"
  backup_file "$CLAUDE_MD"

  echo "" >> "$CLAUDE_MD"
  echo "<!-- BEGIN SKIN: $SKIN_NAME -->" >> "$CLAUDE_MD"
  cat "$SKIN_ROOT/skin/identity/CLAUDE_APPEND.md" >> "$CLAUDE_MD"
  echo "<!-- END SKIN: $SKIN_NAME -->" >> "$CLAUDE_MD"
  INSTALLED_FILES+=("$CLAUDE_MD:append")
  echo "  Appended skin context to CLAUDE.md"
fi

# ─── Layer 2: Memory Schema ──────────────────────────────────────────────────

echo ""
echo "Layer 2: Memory Schema"

MEMORY_DIR="$LOBSTER_ROOT/skins/$SKIN_NAME/memory"
install_file "$SKIN_ROOT/skin/memory/schema.json" "$MEMORY_DIR/schema.json"

# ─── Layer 3: Tools ──────────────────────────────────────────────────────────

echo ""
echo "Layer 3: Tools"

TOOLS_DIR="$LOBSTER_ROOT/skins/$SKIN_NAME/tools"
install_file "$SKIN_ROOT/skin/tools/mcp-config.json" "$TOOLS_DIR/mcp-config.json"

for def_file in "$SKIN_ROOT/skin/tools/definitions/"*.json; do
  if [[ -f "$def_file" ]]; then
    install_file "$def_file" "$TOOLS_DIR/definitions/$(basename "$def_file")"
  fi
done

# ─── Layer 4: Scheduled Jobs ─────────────────────────────────────────────────

echo ""
echo "Layer 4: Scheduled Jobs"

JOBS_DIR="$LOBSTER_ROOT/skins/$SKIN_NAME/jobs"
for job_file in "$SKIN_ROOT/skin/jobs/"*.json; do
  if [[ -f "$job_file" ]]; then
    install_file "$job_file" "$JOBS_DIR/$(basename "$job_file")"
  fi
done

# ─── Layer 5: Knowledge Base ─────────────────────────────────────────────────

echo ""
echo "Layer 5: Knowledge Base"

KNOWLEDGE_DIR="$LOBSTER_ROOT/skins/$SKIN_NAME/knowledge"
for doc_file in "$SKIN_ROOT/skin/knowledge/"*; do
  if [[ -f "$doc_file" ]]; then
    install_file "$doc_file" "$KNOWLEDGE_DIR/$(basename "$doc_file")"
  fi
done

# ─── Layer 6: UI ─────────────────────────────────────────────────────────────

echo ""
echo "Layer 6: UI Customization"

UI_DIR="$LOBSTER_ROOT/skins/$SKIN_NAME/ui"
install_file "$SKIN_ROOT/skin/ui/theme.json" "$UI_DIR/theme.json"

for page_file in "$SKIN_ROOT/skin/ui/pages/"*.json; do
  if [[ -f "$page_file" ]]; then
    install_file "$page_file" "$UI_DIR/pages/$(basename "$page_file")"
  fi
done

# ─── Registry Update ─────────────────────────────────────────────────────────

echo ""
echo "Updating skin registry..."

# Build the installed files JSON array
FILES_JSON="["
for f in "${INSTALLED_FILES[@]}"; do
  FILES_JSON+="\"$f\","
done
FILES_JSON="${FILES_JSON%,}]"

# Create or update registry entry
cat > "$SKINS_DIR/$SKIN_NAME.json" <<EOF
{
  "name": "$SKIN_NAME",
  "version": "0.1.0",
  "installed_at": "$(date -u +%Y-%m-%dT%H:%M:%SZ)",
  "package_path": "$SKIN_ROOT",
  "backup_dir": "$BACKUP_DIR"
}
EOF

# ─── Post-Install ─────────────────────────────────────────────────────────────

if [[ -f "$SKIN_ROOT/scripts/post-install.sh" ]]; then
  echo ""
  echo "Running post-install..."
  bash "$SKIN_ROOT/scripts/post-install.sh" "$LOBSTER_ROOT"
fi

# ─── Done ─────────────────────────────────────────────────────────────────────

echo ""
echo "=== Installation Complete ==="
echo ""
echo "The $SKIN_NAME skin has been installed on your Lobster instance."
echo "To uninstall: $SKIN_ROOT/scripts/uninstall.sh --lobster-root $LOBSTER_ROOT"
