# Wiki-Kun Complete Setup Guide

Everything you need to set up your personal LLM-powered knowledge base in one place.

---

## One-Command Setup

```bash
git clone https://github.com/IdoKun/wiki-starter-kit.git
cd wiki-starter-kit
bash setup.sh
```

The script will ask for:
1. **Wiki location** (default: `~/Documents/wiki-kun`)
2. **Set up everything automatically**

Then choose your LLM and add your API key.

---

## Prerequisites

Check that you have:

| Tool | Install |
|------|---------|
| **Node.js 18+** | [nodejs.org](https://nodejs.org) |
| **Git** | [git-scm.com](https://git-scm.com) |
| **Python 3** | [python.org](https://python.org) |
| **Claude Code** (optional) | [claude.ai/code](https://claude.ai/code) |
| **Obsidian** (optional) | [obsidian.md](https://obsidian.md) |

---

## Step 1: Run the Setup Script

```bash
bash setup.sh
```

This handles:
- ✅ Installing `qmd` (BM25 + vector embeddings + LLM reranking)
- ✅ Creating folder structure
- ✅ Copying all templates and scripts
- ✅ Initializing git
- ✅ Registering with qmd and Claude Code

---

## Step 2: Choose Your LLM

### Option A: Claude (Recommended)

1. Get API key: [console.anthropic.com](https://console.anthropic.com) → API Keys → Create Key
2. Set environment variable:
   ```bash
   export ANTHROPIC_API_KEY="sk-ant-..."
   ```
3. Use:
   ```bash
   wiki-ingest              # Claude Haiku (fast, cheap)
   wiki-ingest --model sonnet  # Claude Sonnet (better)
   ```

### Option B: Gemini (Free Tier)

1. Get API key: [aistudio.google.com](https://aistudio.google.com) → Get API Key
2. Set environment variable:
   ```bash
   export GOOGLE_API_KEY="AIz..."
   ```
3. Use:
   ```bash
   wiki-ingest --gemini
   ```

### Option C: Ollama (100% Local & Free)

1. Install: [ollama.ai](https://ollama.ai)
2. Run locally:
   ```bash
   ollama pull mistral
   ollama serve
   ```
3. Use:
   ```bash
   wiki-ingest --ollama
   ```

### Option D: Custom

Edit `scripts/ingest.sh` to connect to any LLM API.

---

## Step 3: Configure Obsidian (Optional)

1. Open Obsidian
2. **"Open folder as vault"** → select your wiki folder
3. **Settings → Files and links:**
   - Attachment folder path: `raw/assets`
   - New file location: `raw/`
   - Use markdown links: ON
4. **Install plugins:**
   - Dataview (for frontmatter queries)
   - Marp Slides (for presentations)
   - Obsidian Web Clipper (for saving articles)
5. **Settings → Hotkeys:**
   - Bind "Download attachments" to `Ctrl+Shift+D`

---

## Step 4: Add Your First Source

**Via Web Clipper:**
1. Open an article → click Obsidian Web Clipper extension
2. Hit `Ctrl+Shift+D` to download images

**Manually:**
```bash
cp ~/Downloads/article.pdf ~/Documents/wiki-kun/raw/
```

**Via Claude Code:**
```
@wiki ingest raw/article.md
```

---

## Step 5: Run Your First Ingest

```bash
wiki-ingest
```

Claude will:
1. Read the source
2. Propose wiki pages
3. Wait for your approval
4. Write the pages
5. Update the changelog

Done! Your wiki is growing.

---

## How It Works

### Three Layers

| Layer | What | Who Edits |
|-------|------|-----------|
| **Raw** (`raw/`) | Source documents (immutable) | You only |
| **Wiki** (`wiki/`) | LLM-generated pages | Claude (via ingest) |
| **Schema** | Rules + instructions | You (CLAUDE.md, config.md) |

### Search: qmd (Hybrid)

`qmd` uses three methods:
1. **BM25** — Fast keyword search
2. **Vector embeddings** — Semantic search
3. **LLM reranking** — Context-aware ranking

All local, no cloud APIs.

---

## Configuration Files

### `CLAUDE.md` — Wiki Maintenance Rules

Tells Claude how to organize. Edit to:
- Define custom entity types
- Change cross-linking rules
- Customize writing style

### `config.md` — Structure & Rules

Documents your wiki. Edit to:
- Define page types
- Explain your workflow
- Document conventions

### `ingest.sh` — LLM Configuration

Controls ingestion. Edit to:
- Change default model
- Add custom API endpoints
- Set embedder options

---

## Environment Variables (Optional)

Create `~/.env`:
```bash
export ANTHROPIC_API_KEY="sk-ant-..."
export GOOGLE_API_KEY="AIz..."
export QMD_MODEL="nomic-embed-text"
```

Then:
```bash
source ~/.env
```

---

## CLI Commands

```bash
# Ingestion
wiki-ingest              # Claude Haiku (default)
wiki-ingest --model sonnet  # Claude Sonnet
wiki-ingest --gemini     # Gemini
wiki-ingest --ollama     # Local Ollama
wiki-ingest --dry-run    # Preview
wiki-ingest --all        # Re-ingest all

# Maintenance
./scripts/update.sh      # Re-index after manual edits
qmd search "topic"       # Search the wiki
qmd status               # Check indexing status
```

---

## Folder Structure

```
wiki-kun/
├── CLAUDE.md            # Claude instructions
├── config.md            # Wiki rules
├── index.md             # Navigation hub
├── log.md               # Changelog
├── coding-logs.md       # Session history
├── how-to.md            # Usage guide
├── raw/                 # Immutable sources
│   └── assets/          # Downloaded images
├── wiki/                # LLM-generated pages
├── presentations/       # Marp slide decks
├── scripts/             # ingest.sh, update.sh
├── .obsidian/           # Obsidian config
├── .claude/             # Claude Code config
└── .git/                # Version control
```

---

## Troubleshooting

**`qmd` not found:**
```bash
npm install -g @tobilu/qmd
```

**API key not working:**
```bash
echo $ANTHROPIC_API_KEY  # verify it's set
# Get a new key at console.anthropic.com
```

**Obsidian not showing wiki:**
1. Verify `raw/assets/` folder exists
2. Check settings → Files and links → attachment folder
3. Restart Obsidian

**Want to use different wiki path:**
```bash
wiki-ingest ~/my-wiki
./scripts/update.sh ~/my-wiki
```

---

## Stack

- **qmd 2.1.0** — Hybrid search (BM25 + vector + reranking)
- **Node.js** — Runtime
- **Obsidian** — IDE (optional)
- **Claude/Gemini/Ollama** — LLM
- **Git** — Version control
- **MCP** — Claude ↔ qmd bridge

---

## Next Steps

1. ✅ Run `bash setup.sh`
2. ✅ Set your API key
3. ✅ Configure Obsidian
4. ✅ Add first source
5. ✅ Run `wiki-ingest`
6. ✅ Start building your second brain

---

## References

- [Karpathy's LLM Wiki Pattern](https://gist.github.com/karpathy/442a6bf555914893e9891c11519de94f)
- [qmd Documentation](https://github.com/tobi/qmd)
- [Obsidian](https://obsidian.md)
- [Claude API](https://console.anthropic.com)

---

**Ready? Run `bash setup.sh` now.** 🚀
