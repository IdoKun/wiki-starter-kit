#!/usr/bin/env bash
# wiki-ingest — detect and ingest all new sources into your wiki
#
# Usage:
#   wiki-ingest                    # ingest with Claude Haiku (default)
#   wiki-ingest --gemini           # ingest with Gemini (uses Google subscription)
#   wiki-ingest --model sonnet     # use Claude Sonnet instead of Haiku
#   wiki-ingest --all              # re-ingest everything
#   wiki-ingest --dry-run          # preview without opening any LLM

set -euo pipefail

WIKI="${1:-$HOME/Documents/wiki-kun}"
FORCE_ALL=false
DRY_RUN=false
MODEL="haiku"       # default Claude model
LLM="claude"        # default LLM: claude or gemini

while [[ $# -gt 0 ]]; do
  case $1 in
    --gemini)      LLM="gemini" ;;
    --claude)      LLM="claude" ;;
    --all)         FORCE_ALL=true ;;
    --dry-run)     DRY_RUN=true ;;
    --model)       MODEL="$2"; shift ;;
    --model=*)     MODEL="${1#--model=}" ;;
    --help|-h)
      echo "Usage: wiki-ingest [--gemini|--claude] [--model haiku|sonnet|opus] [--all] [--dry-run]"
      echo ""
      echo "  (no flags)       Ingest with Claude Haiku (cheap, default)"
      echo "  --gemini         Ingest with Gemini (uses your Google subscription, free)"
      echo "  --claude         Ingest with Claude (explicit)"
      echo "  --model sonnet   Use Claude Sonnet for complex sources"
      echo "  --model opus     Use Claude Opus for best quality"
      echo "  --all            Re-ingest all sources (including already-processed)"
      echo "  --dry-run        Show what would be ingested, don't open any LLM"
      exit 0 ;;
  esac
  shift
done

cd "$WIKI" || { echo "Error: wiki not found at $WIKI"; exit 1; }

# Re-index qmd so search stays current
echo "Updating qmd index..."
qmd update 2>/dev/null || true

# Find all source files (markdown only, skip .gitkeep)
mapfile -t ALL_SOURCES < <(find raw/ -type f -name "*.md" ! -name ".gitkeep" | sort)

if [ ${#ALL_SOURCES[@]} -eq 0 ]; then
  echo "No source files found in raw/. Add files via Obsidian Web Clipper first."
  exit 0
fi

# Detect unprocessed: sources not referenced in any wiki/ frontmatter
NEW_SOURCES=()
for file in "${ALL_SOURCES[@]}"; do
  fname=$(basename "$file")
  if $FORCE_ALL || ! grep -rl "$fname" wiki/ > /dev/null 2>&1; then
    NEW_SOURCES+=("$file")
  fi
done

if [ ${#NEW_SOURCES[@]} -eq 0 ]; then
  echo "All ${#ALL_SOURCES[@]} source(s) already ingested. Nothing to do."
  echo "Run with --all to force re-ingest."
  exit 0
fi

echo ""
echo "Found ${#NEW_SOURCES[@]} unprocessed source(s):"
for f in "${NEW_SOURCES[@]}"; do
  echo "  • $f"
done
echo ""

if $DRY_RUN; then
  echo "(dry-run: not opening LLM)"
  exit 0
fi

# Build ingestion prompt
FILES_LIST=$(printf '  - %s\n' "${NEW_SOURCES[@]}")

PROMPT="Ingest these new source files into the wiki.

Files to ingest:
$FILES_LIST

Instructions:
1. Read each file
2. For ALL files combined, identify which wiki/ pages to create or update
3. Present a single consolidated plan (don't ask for approval per-file)
4. Wait for my approval
5. After approval, write all pages and update log.md

Do NOT start writing until I approve the plan."

# Launch the chosen LLM
if [ "$LLM" = "gemini" ]; then
  echo "Ingesting with Gemini..."
  echo "$PROMPT" | claude --model gemini
elif [ "$LLM" = "claude" ]; then
  echo "Ingesting with Claude $MODEL..."
  echo "$PROMPT" | claude --model "$MODEL"
else
  echo "Unknown LLM: $LLM"
  exit 1
fi
