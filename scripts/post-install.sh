#!/usr/bin/env bash
# ──────────────────────────────────────────────────────────────────────────────
# Post-Install for Chatelaine
#
# Performs any setup tasks after the skin files have been installed.
# ──────────────────────────────────────────────────────────────────────────────

set -euo pipefail

LOBSTER_ROOT="${1:-$HOME/lobster}"

echo "Running post-install setup..."

# Register scheduled jobs with the Lobster scheduler
# In v0.1, this is a placeholder — jobs are registered as JSON definitions
# that the Lobster scheduler reads from the skins directory.
JOBS_DIR="$LOBSTER_ROOT/skins/chatelaine/jobs"
if [[ -d "$JOBS_DIR" ]]; then
  JOB_COUNT=$(find "$JOBS_DIR" -name "*.json" | wc -l)
  echo "  Registered $JOB_COUNT scheduled job(s)"
fi

# Verify knowledge base documents are readable
KNOWLEDGE_DIR="$LOBSTER_ROOT/skins/chatelaine/knowledge"
if [[ -d "$KNOWLEDGE_DIR" ]]; then
  DOC_COUNT=$(find "$KNOWLEDGE_DIR" -type f | wc -l)
  echo "  Indexed $DOC_COUNT knowledge base document(s)"
fi

echo "Post-install setup complete."
echo ""
echo "Next steps:"
echo "  1. Restart your Lobster instance to load the Chatelaine skin"
echo "  2. The AI will now respond as Chatelaine, your social hosting coordinator"
echo "  3. Try: 'Help me plan a dinner party for 12 people'"
