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
mkdir -p "$WIKI"/{raw/assets,wiki,presentations}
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
EOF
  git -C "$WIKI" add .
  git -C "$WIKI" commit -q -m "Initial wiki-kun setup"
  ok "Git repo initialised"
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
echo -e "${YELLOW}Manual steps remaining:${NC}"
echo ""
echo "  1. Open Obsidian → 'Open folder as vault' → $WIKI"
echo "     Settings → Files and links:"
echo "       New link format        →  Relative path to file"
echo "       Use [[Wikilinks]]      →  OFF"
echo "       Default new notes      →  raw/"
echo "       Attachment folder      →  raw/assets"
echo "     Hotkeys → bind 'Download attachments for current file' → Ctrl+Shift+D"
echo ""
echo "  2. Install Obsidian plugins:"
echo "       • Obsidian Web Clipper  (browser extension — obsidian.md/clipper)"
echo "       • Dataview              (Community Plugins)"
echo "       • Marp Slides           (Community Plugins, optional)"
echo ""
echo "  3. (Optional) Download local embedding models for semantic search:"
echo "       qmd model list"
echo "       qmd model download <model>"
echo "       qmd embed"
echo ""
echo "  See how-to.md for the full usage guide."
echo ""
