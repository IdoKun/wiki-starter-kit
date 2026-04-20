---
title: How-To Guide
type: meta
tags: [meta, usage, documentation]
created: 2026-04-09
updated: 2026-04-16
---

# How-To: Wiki-Kun

---

## The Workflow

Three steps, every time:

```
1. Drop a source into raw/        ← via Obsidian Web Clipper or manually
2. Run wiki-ingest (or tell Claude) ← Claude reads raw/, proposes wiki/ pages
3. Approve → wiki grows             ← Claude writes, logs the change
```

That's it. `raw/` is your inbox. `wiki/` is your knowledge base.

---

## Step 1 — Adding a Source

### Via Obsidian Web Clipper (recommended for articles)

1. Open the article in your browser
2. Click the **Obsidian Web Clipper** extension → save
3. It lands in `raw/` automatically
4. Hit `Ctrl+Shift+D` to download all images to `raw/assets/`

### Manually

Drop any `.md`, `.txt`, or `.pdf` directly into `raw/`. That's it.

### Via Claude (URL or pasted text)

Tell Claude:
> "Ingest this: [URL or paste text]"

Claude fetches/reads it, treats it as a source, and jumps straight to proposing wiki pages.

---

## Step 2 — Ingesting (Running the LLM)

### Option A: Terminal command (batch)

```bash
wiki-ingest              # detect all new files in raw/, ingest with Claude Haiku
wiki-ingest --gemini     # use Gemini instead (free via Google subscription)
wiki-ingest --model sonnet  # use Claude Sonnet for richer output
wiki-ingest --dry-run    # preview what would be ingested, no LLM opened
wiki-ingest --all        # re-ingest everything, not just new files
```

`wiki-ingest` auto-detects which files in `raw/` haven't been referenced in any `wiki/` page yet.

You can modify `scripts/ingest.sh` to use your preferred LLM (Claude, Gemini, local Ollama, etc.).

### Option B: Tell Claude directly (in this session)

> "Ingest `raw/my-article.md`"
> "Ingest everything new in raw/"

Claude reads the file, proposes pages, waits for your approval, then writes.

---

## Step 3 — Review & Approve

Claude always proposes before writing:

```
Proposed changes:
- Create wiki/zettelkasten.md (new concept page)
- Update wiki/productivity.md (add section on note-taking)
```

Reply `yes` / `go ahead` / `do it` — or give feedback to adjust.
After writing, Claude appends a change entry to `log.md`.

---

## Querying the Wiki

Ask Claude anything in natural language:

> "What do I know about [topic]?"
> "Summarise my notes on [subject]"
> "Find everything tagged machine-learning"
> "What pages mention [person]?"

Claude uses qmd (the local search engine) under the hood — BM25 keyword search + vector embeddings + LLM reranking. You don't need to think about it.

---

## Keeping the Index Fresh

Periodically (monthly?) ask Claude:
> "Lint the wiki — check for contradictions, orphan pages, outdated info, missing cross-references"

Claude will review the entire `wiki/` and suggest updates.

---

## Customizing Your Setup

### Choose Your LLM

Edit `scripts/ingest.sh` to specify your preferred LLM:
- **Claude Haiku** (fast, cheap) — default
- **Claude Sonnet** (better quality) — edit line with `--model sonnet`
- **Gemini** (free tier) — use `--gemini` flag
- **Ollama local** — modify the script to call a local model
- **Any other LLM** — add a new branch to the script

The system is flexible. You control which LLM processes your sources.

### Customize the Schema

Edit `CLAUDE.md` to change how the LLM organizes your wiki:
- Define custom page types (beyond concept/entity/topic)
- Add domain-specific instructions (e.g., for research, writing, business)
- Change how pages are cross-linked
- Modify the frontmatter structure

---

## Troubleshooting

### `wiki-ingest` says nothing to do

All sources in `raw/` have been referenced in `wiki/` pages. Run with `--all` to force re-ingest:
```bash
wiki-ingest --all
```

### Pages got out of sync after manual editing

Run the update script to re-index everything:
```bash
./scripts/update.sh
```

This re-indexes and re-embeds the entire `wiki/` with qmd.

### Obsidian isn't showing the wiki properly

Make sure:
1. Attachment folder is set to `raw/assets/` (Obsidian → Settings → Files and links)
2. New notes location is set to `raw/` (same settings panel)
3. Relative links are enabled (Settings → Files and links → Use markdown links OFF)
