#!/usr/bin/env bash
# wiki-update — re-index and re-embed the wiki after editing in Obsidian
#
# Run this after:
#   - Editing pages in Obsidian
#   - Adding files manually to raw/
#   - Any bulk changes outside of Claude

set -euo pipefail

WIKI="${1:-$HOME/Documents/wiki-kun}"
cd "$WIKI" || { echo "Error: wiki not found at $WIKI"; exit 1; }

echo "Re-indexing wiki..."
qmd update

echo "Refreshing embeddings..."
qmd embed

echo ""
echo "Done. Wiki updated and indexed."
