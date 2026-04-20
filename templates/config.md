# Wiki Config

Rules and structure for how this wiki operates.

## Philosophy

This wiki follows the Karpathy LLM wiki pattern:
- **Raw** materials are immutable (articles, PDFs, notes, URLs)
- **Wiki** pages are LLM-generated summaries, always derived from raw sources
- **Log** tracks every change chronologically
- Claude maintains the wiki; I curate sources and ask questions

## Folder Structure

```
wiki-kun/
├── index.md            # Navigation hub
├── config.md           # This file — rules and structure
├── log.md              # Chronological change log
├── coding-logs.md      # Coding session history
├── how-to.md           # Usage guide
├── CLAUDE.md           # Claude Code instructions
├── .gitignore
├── presentations/      # Marp slide decks (optional)
├── raw/                # RAW LAYER — immutable, never edited by Claude
│   └── assets/         # Downloaded images (Obsidian attachment folder)
└── wiki/               # LLM-generated knowledge pages (flat)
    └── <page>.md
```

## Page Types

Pages live flat in `wiki/`. The `type` frontmatter field classifies them for Dataview — no folder hierarchy required.

- `type: concept` — an idea or framework (e.g., `zettelkasten.md`)
- `type: entity` — a person, tool, project, or company (e.g., `andrej-karpathy.md`)
- `type: topic` — a broad subject area (e.g., `machine-learning.md`)

## Workflow

### Adding a Source
1. Drop a file in `raw/` or give Claude a URL
2. Claude proposes: which `wiki/` pages to create/update, what to extract
3. You review and approve
4. Claude writes/updates pages directly in `wiki/` and appends to `log.md`

### Querying
- Ask Claude anything — it will use qmd to search the wiki
- Claude synthesizes answers from relevant pages

### Maintenance (Lint)
- Periodically ask Claude to "lint the wiki"
- Claude checks for: broken cross-references, outdated info, missing sources, orphaned pages

## YAML Frontmatter

Every page in `wiki/` must have this frontmatter (enables Dataview queries in Obsidian):

```yaml
---
title: Page Title
type: concept | entity | topic
tags: [tag1, tag2]
created: YYYY-MM-DD
updated: YYYY-MM-DD
sources:
  - ../raw/file.md
related:
  - ../wiki/other-page.md
---
```

## Writing Style Rules

- Pages are factual and concise — no fluff
- Every claim links to a source
- Cross-reference liberally using `[Page Name](../wiki/page.md)`
- Dates use ISO format: `YYYY-MM-DD`
- First-person perspective ("I" = the wiki owner)

## Obsidian Integration

- **Web Clipper** → saves to `raw/`
- **Default new notes location** → `raw/`
- **Attachment folder** → `raw/assets/`
- **Graph view** → shows cross-references between pages
- **Dataview plugin** → queries frontmatter (tags, dates, type)
- **Marp plugin** → renders `presentations/` as slide decks
- **Git** → full version history, run `git log` to see changes
