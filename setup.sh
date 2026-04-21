#!/usr/bin/env bash
# wiki-kun starter kit — automated setup
# Usage: bash setup.sh [optional-wiki-path]

set -euo pipefail

GREEN='\033[0;32m'; YELLOW='\033[1;33m'; RED='\033[0;31m'; NC='\033[0m'
ok()   { echo -e "${GREEN}✓${NC} $1"; }
warn() { echo -e "${YELLOW}!${NC} $1"; }
fail() { echo -e "${RED}✗${NC} $1"; exit 1; }
step() { echo -e "\n${YELLOW}▶ $1${NC}"; }

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# ── Wiki path ──────────────────────────────────────────────────────────────────
if [[ $# -gt 0 ]]; then
  WIKI="$1"
else
  read -rp "Wiki location [~/Documents/wiki-kun]: " WIKI
  WIKI="${WIKI:-$HOME/Documents/wiki-kun}"
fi
WIKI="${WIKI/#\~/$HOME}"

echo ""
echo "Setting up wiki at: $WIKI"

# ── Check dependencies ─────────────────────────────────────────────────────────
step "Checking dependencies"
command -v node  >/dev/null 2>&1 || fail "Node.js not found — install from nodejs.org"
ok "Node.js $(node --version)"
command -v npm   >/dev/null 2>&1 || fail "npm not found — install from nodejs.org"
ok "npm $(npm --version)"
command -v git   >/dev/null 2>&1 || fail "git not found"
ok "git $(git --version | cut -d' ' -f3)"
command -v python3 >/dev/null 2>&1 || fail "python3 not found (needed for settings.json update)"
ok "python3 $(python3 --version | cut -d' ' -f2)"
command -v claude >/dev/null 2>&1 && ok "Claude Code CLI found" || warn "Claude Code CLI not found — install from claude.ai/code (skipping MCP step)"

# ── Install qmd ────────────────────────────────────────────────────────────────
step "Installing qmd"
if command -v qmd >/dev/null 2>&1; then
  ok "qmd already installed ($(qmd --version 2>/dev/null || echo 'unknown version'))"
else
  npm install -g @tobilu/qmd
  ok "qmd installed"
fi

# ── Create directory structure ─────────────────────────────────────────────────
step "Creating wiki structure"
mkdir -p "$WIKI"/{raw/assets,wiki,presentations,scripts}
ok "Directories created"

# ── Copy templates ─────────────────────────────────────────────────────────────
step "Copying template files"
TEMPLATES="$SCRIPT_DIR/templates"
USERNAME="$(whoami)"

for tpl in "$TEMPLATES"/*.md; do
  fname="$(basename "$tpl")"
  dest="$WIKI/$fname"
  if [[ -f "$dest" ]]; then
    warn "$fname already exists — skipping"
  else
    sed "s/{{USERNAME}}/$USERNAME/g; s|{{WIKI_PATH}}|$WIKI|g" "$tpl" > "$dest"
    ok "Created $fname"
  fi
done

# ── Copy scripts ───────────────────────────────────────────────────────────────
step "Copying scripts"
if [[ -d "$SCRIPT_DIR/scripts" ]]; then
  for script in "$SCRIPT_DIR/scripts"/*.sh; do
    fname="$(basename "$script")"
    dest="$WIKI/scripts/$fname"
    if [[ -f "$dest" ]]; then
      warn "$fname already exists — skipping"
    else
      cp "$script" "$dest"
      chmod +x "$dest"
      ok "Created $fname"
    fi
  done
fi

# ── Copy .obsidian and .claude configs ──────────────────────────────────────────
step "Copying configuration directories"
if [[ -d "$SCRIPT_DIR/.obsidian" ]]; then
  cp -r "$SCRIPT_DIR/.obsidian" "$WIKI/"
  ok "Obsidian config copied"
fi
if [[ -d "$SCRIPT_DIR/.claude" ]]; then
  cp -r "$SCRIPT_DIR/.claude" "$WIKI/"
  ok "Claude Code config copied"
fi

# ── Git init ───────────────────────────────────────────────────────────────────
step "Initialising git repo"
if [[ -d "$WIKI/.git" ]]; then
  ok "Git repo already exists"
else
  git -C "$WIKI" init -q
  cat > "$WIKI/.gitignore" << 'EOF'
# Obsidian local state
.obsidian/workspace.json
.obsidian/workspace-mobile.json
.obsidian/cache

# Obsidian plugins (reinstallable — only track settings)
.obsidian/plugins/

# macOS
**/.DS_Store

# Obsidian trash
.trash/

# Environment variables (store API keys locally, don't commit)
.env
.env.local
EOF
  git -C "$WIKI" add .
  git -C "$WIKI" commit -q -m "Initial wiki-kun setup"
  ok "Git repo initialised"
fi

# ── LLM Choice ─────────────────────────────────────────────────────────────────
step "Choosing LLM for ingestion"
echo ""
echo "  Which LLM would you like to use for wiki ingestion?"
echo ""
echo "  1) Claude (Anthropic)  — Recommended, most capable"
echo "  2) Gemini (Google)     — Free tier available"
echo "  3) Ollama (Local)      — 100% private, free"
echo "  4) Skip for now        — Configure later"
echo ""
read -rp "Choose 1-4 [1]: " LLM_CHOICE
LLM_CHOICE="${LLM_CHOICE:-1}"

case "$LLM_CHOICE" in
  1)
    step "Claude API setup"
    echo "Get your API key from: https://console.anthropic.com/api/keys"
    echo ""
    read -rsp "Enter your Anthropic API key (hidden): " ANTHROPIC_API_KEY
    echo ""
    
    read -rp "Default model (haiku/sonnet) [haiku]: " DEFAULT_MODEL
    DEFAULT_MODEL="${DEFAULT_MODEL:-haiku}"
    
    ENV_CONTENT="export ANTHROPIC_API_KEY=\"$ANTHROPIC_API_KEY\""
    ENV_CONTENT="${ENV_CONTENT}"$'\n'"export LLM_MODEL=\"$DEFAULT_MODEL\""
    ENV_COMMENT="Claude (Anthropic) — using $DEFAULT_MODEL model"
    ok "Claude configured"
    ;;
  2)
    step "Gemini API setup"
    echo "Get your API key from: https://aistudio.google.com/app/apikey"
    echo ""
    read -rsp "Enter your Google API key (hidden): " GOOGLE_API_KEY
    echo ""
    
    ENV_CONTENT="export GOOGLE_API_KEY=\"$GOOGLE_API_KEY\""
    ENV_COMMENT="Gemini (Google)"
    ok "Gemini configured"
    ;;
  3)
    step "Ollama setup"
    echo "Make sure Ollama is running: ollama serve"
    echo ""
    read -rp "Ollama base URL [http://localhost:11434]: " OLLAMA_URL
    OLLAMA_URL="${OLLAMA_URL:-http://localhost:11434}"
    
    read -rp "Model name (mistral/llama2/etc) [mistral]: " OLLAMA_MODEL
    OLLAMA_MODEL="${OLLAMA_MODEL:-mistral}"
    
    ENV_CONTENT="export OLLAMA_BASE_URL=\"$OLLAMA_URL\""
    ENV_CONTENT="${ENV_CONTENT}"$'\n'"export OLLAMA_MODEL=\"$OLLAMA_MODEL\""
    ENV_COMMENT="Ollama (local) — $OLLAMA_MODEL model"
    ok "Ollama configured"
    ;;
  *)
    warn "Skipping LLM setup — configure manually later"
    ENV_CONTENT=""
    ENV_COMMENT="Not configured during setup"
    ;;
esac

# ── Store API keys in .env ─────────────────────────────────────────────────────
step "Creating .env file"
if [[ -n "$ENV_CONTENT" ]]; then
  ENV_FILE="$WIKI/.env"
  cat > "$ENV_FILE" << EOF
# Wiki-Kun Environment Variables
# DO NOT commit this file (it's in .gitignore)
# Source this before running: source .env

# LLM Configuration: $ENV_COMMENT
$ENV_CONTENT

# Optional: qmd embedding model
# export QMD_MODEL="nomic-embed-text"
EOF
  ok ".env created at $WIKI/.env"
  warn "Add this to your shell profile to auto-load:"
  echo "    cd $WIKI && source .env"
else
  warn ".env not created (no LLM selected)"
fi

# ── Register qmd collection ────────────────────────────────────────────────────
step "Registering qmd collection"
if qmd collection list 2>/dev/null | grep -q "wiki-kun"; then
  ok "qmd collection 'wiki-kun' already registered"
else
  qmd collection add "$WIKI" --name wiki-kun
  qmd context add "qmd://wiki-kun" "Personal second brain wiki — maintained with Claude Code"
  ok "qmd collection registered"
fi

# ── Register qmd as Claude Code MCP server ─────────────────────────────────────
step "Registering qmd MCP server"
if command -v claude >/dev/null 2>&1; then
  if claude mcp list 2>/dev/null | grep -q "qmd"; then
    ok "qmd MCP server already registered"
  else
    claude mcp add --scope user qmd -- qmd mcp
    ok "qmd MCP server registered"
  fi
else
  warn "Claude Code not found — skipping MCP registration"
  warn "Run once installed: claude mcp add --scope user qmd -- qmd mcp"
fi

# ── Create session logging script ──────────────────────────────────────────────
step "Creating session logging script"
LOG_SCRIPT="$HOME/.claude/scripts/log-session.sh"
mkdir -p "$(dirname "$LOG_SCRIPT")"

if [[ -f "$LOG_SCRIPT" ]]; then
  ok "log-session.sh already exists"
else
  cat > "$LOG_SCRIPT" << EOF
#!/usr/bin/env bash
echo "" >> "$WIKI/coding-logs.md"
echo "---" >> "$WIKI/coding-logs.md"
echo "_Session ended: \$(date '+%Y-%m-%d %H:%M:%S')_" >> "$WIKI/coding-logs.md"
echo "" >> "$WIKI/coding-logs.md"
EOF
  chmod +x "$LOG_SCRIPT"
  ok "log-session.sh created at $LOG_SCRIPT"
fi

# ── Add Stop hook to ~/.claude/settings.json ──────────────────────────────────
step "Adding session logging hook to Claude Code"
SETTINGS_FILE="$HOME/.claude/settings.json"
mkdir -p "$(dirname "$SETTINGS_FILE")"

RESULT=$(python3 - "$LOG_SCRIPT" "$SETTINGS_FILE" << 'PYEOF'
import json, sys, os

log_script  = sys.argv[1]
settings_path = sys.argv[2]

settings = {}
if os.path.exists(settings_path):
    try:
        with open(settings_path) as f:
            content = f.read().strip()
            if content:
                settings = json.loads(content)
    except (json.JSONDecodeError, ValueError):
        pass

settings.setdefault("hooks", {})
settings["hooks"].setdefault("Stop", [])

hook_cmd = f"bash {log_script}"
already_exists = any(
    h.get("type") == "command" and h.get("command") == hook_cmd
    for entry in settings["hooks"]["Stop"]
    for h in entry.get("hooks", [])
)

if not already_exists:
    settings["hooks"]["Stop"].append({
        "matcher": "",
        "hooks": [{"type": "command", "command": hook_cmd}]
    })
    with open(settings_path, "w") as f:
        json.dump(settings, f, indent=2)
    print("added")
else:
    print("exists")
PYEOF
)

if [[ "$RESULT" == "added" ]]; then
  ok "Stop hook added to ~/.claude/settings.json"
else
  ok "Stop hook already present in ~/.claude/settings.json"
fi

# ── Initial qmd index ──────────────────────────────────────────────────────────
step "Indexing wiki"
cd "$WIKI"
qmd update 2>/dev/null || true
ok "qmd index updated"

# ── Done ───────────────────────────────────────────────────────────────────────
echo ""
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}  Wiki-Kun setup complete!${NC}"
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""
echo "  Wiki: $WIKI"
echo ""
echo -e "${GREEN}Next steps:${NC}"
echo ""
echo "  1. Load your environment:"
echo "     cd $WIKI"
echo "     source .env"
echo ""
echo "  2. Configure Obsidian:"
echo "     • Open Obsidian → 'Open folder as vault' → $WIKI"
echo "     • Settings → Files and links:"
echo "       - New link format        →  Relative path to file"
echo "       - Use [[Wikilinks]]      →  OFF"
echo "       - Default new notes      →  raw/"
echo "       - Attachment folder      →  raw/assets"
echo "     • Hotkeys → bind 'Download attachments for current file' → Ctrl+Shift+D"
echo ""
echo "  3. Install Obsidian plugins:"
echo "     • Obsidian Web Clipper  (browser extension — obsidian.md/clipper)"
echo "     • Dataview              (Community Plugins)"
echo "     • Marp Slides           (Community Plugins, optional)"
echo ""
echo "  4. Add your first source (drop into $WIKI/raw/)"
echo ""
echo "  5. Ingest it:"
echo "     wiki-ingest"
echo ""
echo "  See setup.md and how-to.md for more details."
echo ""
