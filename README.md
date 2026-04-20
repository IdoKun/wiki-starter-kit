# Wiki-Kun: A Personal Knowledge Base Starter Kit

> **Inspired by Andrei Karpathy's LLM Wiki Pattern**

A lightweight, AI-powered personal knowledge base that turns raw sources into a structured, searchable wiki. Drop sources into `raw/`, Claude organizes them into `wiki/`, and you maintain a living knowledge base with zero friction.

This is an opinionated implementation of [Andrei Karpathy's LLM Wiki pattern](https://gist.github.com/karpathy/442a6bf555914893e9891c11519de94f) — a breakthrough approach to building persistent, compounding knowledge bases where LLMs handle the tedious bookkeeping while you focus on curation and thinking.

---

## Core Concept

Instead of traditional RAG (retrieve, then synthesize at query time), the LLM incrementally builds and maintains a **persistent wiki** that sits between you and your raw sources:

- **Raw sources** (`raw/`) — Immutable. Your source of truth.
- **The wiki** (`wiki/`) — LLM-generated markdown files. Structured, cross-linked, maintained.
- **The schema** (`CLAUDE.md`) — Instructions for how the LLM should organize and update the wiki.

When you add a new source:
1. Claude reads it
2. Extracts key information
3. Writes/updates wiki pages
4. Maintains cross-references and an index
5. Logs the change

The knowledge compounds. You never re-derive it on every query.

---

## Features

- 🤖 **LLM-agnostic** — Works with Claude, Gemini, Ollama, or any LLM you choose. Default: Claude Haiku (fast, cheap)
- 🔍 **Local search** — `qmd` for BM25 + vector search (no external APIs)
- 📝 **Markdown-native** — Plain text, git-friendly, Obsidian-compatible
- 🔗 **Cross-linked** — Automatic entity extraction and backlinks
- 📊 **Obsidian integration** — Graph view, tags, community plugins, Web Clipper
- 📋 **Versioned** — Git-backed; full history of your wiki's evolution
- 🎨 **Customizable** — Adapt the schema to your needs (personal, research, team, etc.)
- 📜 **Session logging** — Automatic recording of what Claude did and when
- 🚀 **Scripts included** — `ingest.sh` and `update.sh` for workflow automation

---

## Prerequisites

| Tool | Version | Install |
|------|---------|---------|
| Node.js | 18+ | [nodejs.org](https://nodejs.org) |
| Git | Any | [git-scm.com](https://git-scm.com) |
| Claude Code CLI | Latest | `claude.ai/code` (or `claude` in terminal) |
| Obsidian | Latest | [obsidian.md](https://obsidian.md) (optional but recommended) |

---

## Quick Start

### 1. Clone or download this repo

```bash
git clone https://github.com/yourusername/wiki-starter-kit.git
cd wiki-starter-kit
```

### 2. Run the setup script

```bash
bash setup.sh
```

The script will:
- Ask for a wiki location (default: `~/Documents/wiki-kun`)
- Install `qmd` (local search engine) globally
- Create folder structure (`raw/`, `wiki/`, `presentations/`)
- Copy template files and scripts
- Initialize a git repo
- Register the wiki with `qmd`
- Set up Claude Code integration
- Copy Obsidian and Claude configuration files

### 3. Follow the printed instructions

After the script finishes, you'll see manual setup steps for:
- Opening the wiki folder in Obsidian
- Configuring Obsidian Web Clipper
- Testing your first ingest

That's it. You're ready to start building your wiki.

---

## Usage

### Adding Sources

#### Via Obsidian Web Clipper (Recommended)

1. Open an article in your browser
2. Click the **Obsidian Web Clipper** extension
3. Choose your wiki vault → save
4. Articles land in `raw/` automatically
5. Run `wiki-ingest` to process

#### Manually

Drop `.md`, `.txt`, `.pdf`, or `.docx` files directly into `raw/`.

#### Via Claude (Claude Code session)

In a Claude Code session:
```
@wiki ingest this: [URL or paste text]
```

Claude fetches it, reads it, and proposes wiki pages directly.

---

### Ingesting Sources

```bash
# Ingest new raw/ files with Claude Haiku (fast, cheap)
wiki-ingest

# Use Gemini instead (free tier available)
wiki-ingest --gemini

# Use Sonnet for richer analysis (higher cost)
wiki-ingest --model sonnet

# Preview what would be ingested (dry-run)
wiki-ingest --dry-run

# Re-ingest everything (not just new files)
wiki-ingest --all
```

The LLM will:
1. Read each raw source
2. Propose wiki pages (summaries, entity pages, connections)
3. Ask for approval
4. Write/update the wiki
5. Update `index.md` and `log.md`

**Choose your LLM**: By default, `wiki-ingest` uses Claude Haiku. You can modify `scripts/ingest.sh` to use **any LLM** — Gemini, local Ollama models, or your custom API. The system is designed to be flexible.

---

### Querying the Wiki

```bash
# Search for a topic
qmd search "machine learning"

# Search with re-ranking (slower, more accurate)
qmd search "machine learning" --rerank

# View the index
cat wiki/index.md

# Browse in Obsidian
# Open your wiki vault → graph view shows connections
```

---

### Maintaining the Wiki

Periodically ask Claude to "lint" the wiki:

```
@wiki lint — check for contradictions, orphan pages,
missing cross-references, stale claims
```

The LLM will suggest:
- Pages that need updates
- Contradictions between sources
- Connections you may have missed
- Questions to investigate further

---

## Project Structure

```     ← You are here
├── setup.sh                     ← Automated setup script
├── setup.md                     ← Manual setup guide
├── .gitignore                   ← Git ignore rules
├── LINKEDIN_POSTS.txt           ← Post templates for sharing
├── templates/
│   ├── CLAUDE.md               ← Instructions for Claude (how to maintain the wiki)
│   ├── config.md               ← Rules and structure
│   ├── index.md                ← Navigation hub
│   ├── log.md                  ← Changelog template
│   ├── coding-logs.md          ← Session history template
│   └── how-to.md               ← Usage guide
├── scripts/
│   ├── ingest.sh               ← Batch ingest sources (supports Claude, Gemini, Ollama)
│   └── update.sh               ← Re-index after manual edits
├── .obsidian/
│   ├── app.json                ← Obsidian app settings (attachment folder, default location)
│   └── appearance.json         ← Obsidian appearance
├── .claude/
│   └── settings.local.json     ← Claude Code permissions
└── (your wiki is created at ~/Documents/wiki-kun or your chosen location)
```

After setup, your wiki structure will be:

```
wiki-kun/
├── raw/                        ← Drop sources here
│   ├── assets/                 ← Downloaded images
│   └── [article.md, paper.pdf, etc.]
├── wiki/                       ← LLM-generated knowledge pages
│   ├── index.md                ← Catalog of all pages
│   ├── log.md                  ← Chronological change log
│   ├── CLAUDE.md               ← Instructions for Claude
│   ├── config.md               ← Wiki rules
│   └── [page1.md, page2.md, ...]  ← Your knowledge base
├── presentations/              ← Marp slide decks
├── scripts/                    ← Bash utilities
├── .obsidian/                  ← Obsidian configuration
├── .git/                       ← Full version history
└── .gitignore                  ← What to exclude from git
│   └── [wiki pages]
└── presentations/        ← Generated slides, reports
```

---

## Configuration

### Customize the Schema (`CLAUDE.md`)

The `CLAUDE.md` file tells Claude how to organize your wiki. It includes:
- Entity types (people, concepts, documents)
- Page formats and naming conventions
- Indexing rules
- Cross-reference rules
- Workflows (ingest, query, lint)

Edit it to match your domain. Examples:
- **Personal**: Track goals, health, psychology, self-improvement
- **Research**: Deep dives into specific topics
- **Books**: Chapter summaries, character pages, themes
- **Business**: Internal knowledge base from Slack, meeting notes, customer calls
- **Competitive analysis**: Due diligence, trip planning, hobby research

---

## Tips & Tricks

- **Web Clipper**: Use Obsidian's Web Clipper to quickly save articles
- **Image downloads**: In Obsidian Settings → Files and links → set attachment folder to `raw/assets/`, then `Ctrl+Shift+D` to download images
- **Graph view**: Use Obsidian's graph view to see connections and identify orphan pages
- **Frontmatter**: Add YAML frontmatter to wiki pages (tags, dates, source counts) — `qmd` and Obsidian's Dataview plugin can use this
- **Version control**: Your wiki is a git repo — branch, commit, and explore different synthesis paths
- **Marp**: Use Marp for markdown-based presentations (Obsidian has a plugin)

---

## Why This Works

**The tedious part of maintaining a knowledge base isn't reading or thinking—it's bookkeeping.**

Humans abandon wikis because maintenance burden grows f. Gemini and Ollama offer free alternatives
- **Not collaborative**: Built for individual use; enterprise multi-user systems need additional structure
- **Search at scale**: Beyond ~1000 pages, consider implementing a dedicated vector database for faster retrieval
The pattern separates concerns:
- **You**: Curate sources, ask questions, define structure
- **Claude**: Summarize, cross-reference, file, maintain consistency

The wiki becomes a **compounding artifact**. Ask a subtle question that synthesizes five sources, and you already have the connections. The LLM built them once; you benefit forever.

---

## Limitations & Caveats

- **LLMs can hallucinate**: Review summaries and cross-references periodically
- **Small to medium scale**: Works well up to ~500 sources. Larger corpora benefit from a proper knowledge graph layer
- **Cost**: Using Claude Sonnet adds up; Haiku is cheap and usually sufficient
- **Not collaborative**: Built for individual use; enterprise multi-user systems need additional structure

---

## Further Reading

- **[Andrei Karpathy's LLM Wiki (Original Pattern)](https://gist.github.com/karpathy/442a6bf555914893e9891c11519de94f)** — The foundational idea
- **[Vannevar Bush's Memex (1945)](https://en.wikipedia.org/wiki/Memex)** — The inspiration: personal, curated knowledge with associative trails
- **[Obsidian](https://obsidian.md)** — Your IDE for reading and browsing the wiki
- **[qmd](https://github.com/tobi/qmd)** — Local search engine (BM25 + vector + LLM re-ranking)

---

## Contributing

This is a personal starter kit, but improvements are welcome. If you extend it or adapt it for your domain, consider sharing your schema or workflow.

---

## License

MIT — Use, modify, share freely.

---

## Acknowledgments

- **Andrei Karpathy** for the breakthrough [LLM Wiki pattern](https://gist.github.com/karpathy/442a6bf555914893e9891c11519de94f)
- **Vannevar Bush** for the original vision of associative trails
- **Claude (Anthropic)** for capable code and reasoning assistance
- **Obsidian** for an excellent local-first note-taking platform

---

**Ready to start?** Run `bash setup.sh` and begin ingesting sources.
