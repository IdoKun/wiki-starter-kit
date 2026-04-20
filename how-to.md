# How-To: Wiki-Kun

---

## The Workflow

Three steps, every time:

```
1. Drop a source into raw/          ← via Obsidian Web Clipper or manually
2. Run wiki-ingest (or tell Claude) ← Claude reads raw/, proposes wiki/ pages
3. Approve → wiki grows             ← Claude writes, logs the change
```

`raw/` is your inbox. `wiki/` is your knowledge base.

---

## Step 1 — Adding a Source

### Via Obsidian Web Clipper (recommended for articles)

1. Open the article in your browser
2. Click the **Obsidian Web Clipper** extension → save
3. It lands in `raw/` automatically
4. Hit `Ctrl+Shift+D` to download all images to `raw/assets/`

### Manually

Drop any `.md`, `.txt`, or `.pdf` directly into `raw/`.

### Via Claude (URL or pasted text)

Tell Claude in a session:
> "Ingest this: [URL or paste text]"

Claude fetches/reads it, treats it as a source, and proposes wiki pages directly.

---

## Step 2 — Ingesting (Running the LLM)

### Option A: Terminal command (batch, recommended)

```bash
wiki-ingest              # detect all new raw/ files, ingest with Claude Haiku
wiki-ingest --gemini     # use Gemini instead (free via Google subscription)
wiki-ingest --model sonnet  # richer output, higher cost
wiki-ingest --dry-run    # preview what would be ingested, no LLM opened
wiki-ingest --all        # re-ingest everything, not just new files
```

`wiki-ingest` auto-detects which files in `raw/` haven't been referenced in any `wiki/` page yet.

### Option B: Tell Claude directly (in a session)

> "Ingest `raw/my-article.md`"
> "Ingest everything new in raw/"

---

## Step 3 — Review & Approve

Claude always proposes before writing:

```
Proposed changes:
- Create wiki/zettelkasten.md (new concept page)
- Update wiki/productivity.md (add section on note-taking)
```

Reply `yes` / `go ahead` / `do it` — or give feedback to adjust.
After writing, Claude appends an entry to `log.md`.

---

## Querying the Wiki

Ask Claude anything in natural language:

> "What do I know about [topic]?"
> "Summarise my notes on [subject]"
> "Find everything tagged machine-learning"
> "What pages mention [person]?"

Claude uses qmd (local search engine) under the hood — BM25 keyword search + vector embeddings + LLM reranking.

---

## Keeping the Index Fresh

Run this after editing files in Obsidian or adding things manually outside of Claude:

```bash
wiki-update     # re-indexes qmd + refreshes embeddings
```

---

## Other Useful Commands

```bash
# Ask Claude to lint the wiki:
# "lint the wiki"
# Claude checks: orphaned pages, broken refs, missing sources

# Commit a snapshot
git add . && git commit -m "describe what changed"

# See history
git log --oneline
```

---

## Obsidian Setup

### Required Settings

`Settings → Files and links`:
- **New link format** → `Relative path to file`
- **Use [[Wikilinks]]** → OFF
- **Default location for new notes** → `raw/`
- **Attachment folder path** → `raw/assets`

`Settings → Hotkeys`:
- Search `Download attachments for current file` → bind `Ctrl+Shift+D`

### Useful Plugins

| Plugin | Purpose |
|--------|---------|
| **Obsidian Web Clipper** | Clip articles from browser → saves to `raw/` |
| **Dataview** | Query wiki pages by frontmatter (tags, dates, type) |
| **Marp Slides** | Render `presentations/` as slide decks |

### Dataview Queries (embed in any page)

All wiki pages, newest first:
```dataview
TABLE tags, updated FROM "wiki"
SORT updated DESC
```

Pages by tag:
```dataview
LIST FROM "wiki"
WHERE contains(tags, "productivity")
```

Pages missing a source (for linting):
```dataview
TABLE FROM "wiki"
WHERE length(sources) = 0
```

### Graph View

`Ctrl+G` — shows all pages and cross-references. Orphaned pages appear isolated — useful for finding pages that need connecting.

---

## Troubleshooting

**`wiki-ingest` says nothing to do**
- Check `raw/` has `.md` files
- The file may already be referenced in a `wiki/` page — use `--all` to force re-ingest

**qmd MCP not showing in Claude Code**
- Run `claude mcp list` to verify qmd is registered
- Re-register: `claude mcp add --scope user qmd -- qmd mcp`

**Search returning stale results**
- Run `wiki-update`

**Session log not appending**
- Test: `bash ~/.claude/scripts/log-session.sh`
- Check: `tail -5 ~/Documents/wiki-kun/coding-logs.md`

---

## Page Frontmatter

Every page Claude creates in `wiki/` has this frontmatter (enables Dataview):

```yaml
---
title: Page Title
type: concept | entity | topic
tags: [tag1, tag2]
created: YYYY-MM-DD
updated: YYYY-MM-DD
sources:
  - ../raw/source-file.md
related:
  - ../wiki/other-page.md
---
```

- `type` classifies for Dataview queries — no folder hierarchy needed
- Pages live flat in `wiki/`; Claude may create subdirs only if content clearly warrants it
