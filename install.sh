# =========================================================
# ferna-dots — Instalador de symlinks
# =========================================================
# Uso: ./install.sh [--wezterm]
#
# Crea symlinks desde tu home hacia los archivos del repo.
# Ejecutá esto en cada máquina nueva donde clonés el repo.
# =========================================================

set -euo pipefail

DOTS_DIR="$(cd "$(dirname "$0")" && pwd)"
echo "📁 Repo: $DOTS_DIR"
echo ""

# ── Color helpers ──
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

link_file() {
  local src="$1"
  local dest="$2"

  if [ -L "$dest" ]; then
    echo -e "  ${YELLOW}🔗${NC} Ya es symlink: $dest"
    return
  fi

  if [ -f "$dest" ] || [ -d "$dest" ]; then
    echo -e "  ${YELLOW}⚠${NC} Existe: $dest — hacé backup manual y borralo primero"
    return
  fi

  ln -s "$src" "$dest"
  echo -e "  ${GREEN}✅${NC} Linked: $src → $dest"
}

echo "🔗 Creando symlinks..."
echo ""

# ── Zsh ──
link_file "$DOTS_DIR/zsh/.zshrc" "$HOME/.zshrc"
link_file "$DOTS_DIR/zsh/.p10k.zsh" "$HOME/.p10k.zsh"

# ── Tmux ──
link_file "$DOTS_DIR/tmux/.tmux.conf" "$HOME/.tmux.conf"

# ── Neovim ──
link_file "$DOTS_DIR/nvim" "$HOME/.config/nvim"

# ── OpenCode ──
link_file "$DOTS_DIR/opencode" "$HOME/.config/opencode"

# ── Git ──
link_file "$DOTS_DIR/.gitconfig" "$HOME/.gitconfig"

echo ""

# ── WezTerm (Windows) ──
if [[ "${1:-}" == "--wezterm" ]]; then
  WEZTERM_DEST="/mnt/c/Users/ferna/.wezterm.lua"
  if [ -f "$WEZTERM_DEST" ] || [ -L "$WEZTERM_DEST" ]; then
    echo -e "  ${YELLOW}⚠${NC} WezTerm ya existe en: $WEZTERM_DEST"
  else
    cp "$DOTS_DIR/.wezterm.lua" "$WEZTERM_DEST"
    echo -e "  ${GREEN}✅${NC} WezTerm copiado a: $WEZTERM_DEST"
  fi
else
  echo -e "  ${CYAN}💡${NC} Para instalar WezTerm (Windows), ejecutá:"
  echo -e "     ./install.sh --wezterm"
fi

echo ""
echo -e "${GREEN}✅ Hecho.${NC}"
echo -e "${CYAN}📌${NC} Abrí tmux y presioná prefix + I (capital I) para instalar los plugins de TPM."
