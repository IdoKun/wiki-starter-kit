# Wiki-Kun Setup Guide

A personal second-brain wiki: drop sources into `raw/`, Claude writes structured knowledge pages into `wiki/`. Searchable locally via qmd, maintained through Claude Code.

---

## Prerequisites

| Tool | Install |
|------|---------|
| Node.js 18+ | nodejs.org |
| Claude Code CLI | claude.ai/code |
| Obsidian | obsidian.md |
| Git | git-scm.com |

---

## Quick Start

```bash
bash setup.sh
```

The script asks for a wiki location (default: `~/Documents/wiki-kun`) then sets everything up automatically. Follow the printed instructions at the end for the manual steps.

---

## What the Script Does

| Step | What happens |
|------|-------------|
| 1 | Installs `qmd` globally via npm (local BM25 + vector search engine) |
| 2 | Creates `raw/assets/`, `wiki/`, `presentations/` |
| 3 | Copies template files (CLAUDE.md, config.md, index.md, log.md, coding-logs.md) |
| 4 | Initialises a git repo with a sensible `.gitignore` |
| 5 | Registers the wiki as a qmd collection |
| 6 | Adds qmd as a Claude Code MCP server (so Claude can search your wiki) |
| 7 | Creates `~/.claude/scripts/log-session.sh` (appends timestamps to coding-logs.md) |
| 8 | Adds a Stop hook to `~/.claude/settings.json` (auto-runs the log script on session end) |
| 9 | Runs initial `qmd index` |

---

## Manual Steps After the Script

### 1. Obsidian

Open Obsidian → "Open folder as vault" → select your wiki folder.

`Settings → Files and links`:
- **New link format** → `Relative path to file`
- **Use [[Wikilinks]]** → OFF
- **Default location for new notes** → `raw/`
- **Attachment folder path** → `raw/assets`

`Settings → Hotkeys`:
- Search `Download attachments for current file` → bind `Ctrl+Shift+D`

### 2. Install Obsidian Plugins

- **Obsidian Web Clipper** — browser extension (obsidian.md/clipper). Clips articles directly into `raw/`.
- **Dataview** — query wiki pages by frontmatter. Install via Community Plugins.
- **Marp Slides** — render `presentations/` as slide decks. Optional.

### 3. Local Embedding Models (recommended)

Enables semantic/vector search in addition to keyword search:

```bash
qmd model list
qmd model download <embedding-model>
qmd model download <reranking-model>
qmd embed
```

---

## Using Claude Code as the Setup Agent

If you prefer to have Claude do the setup interactively, open a terminal in an empty folder, run `claude`, then paste:

```
Set up a wiki-kun personal wiki in this directory.
Read the setup.md file in wiki-starter-kit/ and execute each step programmatically.
Ask me for any values you need.
```

Claude will read this file and execute the steps for you.

---

## Verifying the Setup

```bash
qmd collection list     # should list wiki-kun
claude mcp list         # should list qmd
qmd status              # should show indexed file count
```

Test session logging: end a Claude Code session and check:
```bash
tail -5 ~/Documents/wiki-kun/coding-logs.md
```
Should show a `_Session ended: ...` timestamp.

---

## Architecture

```
wiki-kun/
├── CLAUDE.md           ← Claude Code instructions (do not rename)
├── config.md           ← wiki rules and structure (human-readable)
├── index.md            ← navigation hub
├── log.md              ← chronological change log
├── coding-logs.md      ← coding session history (auto-appended)
├── how-to.md           ← usage guide
├── raw/                ← SOURCE: immutable, never edited by Claude
│   └── assets/         ← downloaded images
├── wiki/               ← OUTPUT: LLM-generated knowledge pages (flat)
│   └── <page>.md
└── presentations/      ← Marp slide decks (optional)
```

**The flow:** drop sources into `raw/` → run `wiki-ingest` → approve Claude's proposed pages → `wiki/` grows.

---

## CLI Commands

```bash
wiki-ingest              # detect new raw/ files, ingest with Claude Haiku
wiki-ingest --gemini     # use Gemini instead
wiki-ingest --model sonnet  # use Claude Sonnet
wiki-ingest --dry-run    # preview without opening LLM
wiki-ingest --all        # re-ingest everything

wiki-update              # re-index qmd after manual edits in Obsidian
```

---

## References

- [Karpathy LLM Wiki Pattern](https://gist.github.com/karpathy/442a6bf555914893e9891c11519de94f)
- [qmd GitHub](https://github.com/tobi/qmd)
- [Obsidian Web Clipper](https://obsidian.md/clipper)
- [Claude Code Hooks Docs](https://docs.anthropic.com/claude-code/hooks)
