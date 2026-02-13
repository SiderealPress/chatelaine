#!/usr/bin/env bash
# ──────────────────────────────────────────────────────────────────────────────
# Pre-Install Checks for Chatelaine
#
# Validates that the target Lobster instance meets requirements before
# installation proceeds.
# ──────────────────────────────────────────────────────────────────────────────

set -euo pipefail

LOBSTER_ROOT="${1:-$HOME/lobster}"

echo "Running pre-install checks..."

# Check that Lobster root exists
if [[ ! -d "$LOBSTER_ROOT" ]]; then
  echo "FAIL: Lobster installation not found at $LOBSTER_ROOT"
  exit 1
fi

# Check for CLAUDE.md (indicates a configured Lobster instance)
if [[ ! -f "$LOBSTER_ROOT/CLAUDE.md" ]]; then
  echo "WARN: No CLAUDE.md found. The skin will create one, but this may indicate"
  echo "      an unconfigured Lobster instance."
fi

# Check if this skin is already installed
if [[ -f "$LOBSTER_ROOT/.skins/chatelaine.json" ]]; then
  echo "WARN: Chatelaine appears to already be installed."
  echo "      The installer will overwrite the existing installation."
  echo "      To do a clean reinstall, run uninstall.sh first."
fi

echo "Pre-install checks passed."
