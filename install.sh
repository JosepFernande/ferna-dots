#!/bin/bash
# =========================================================
# ferna-dots — Instalador de symlinks
# =========================================================
# Uso: ./install.sh [opciones]
#
# Crea symlinks desde tu home hacia los archivos del repo.
# Ejecutá esto en cada máquina nueva donde clonés el repo.
#
# Opciones:
#   --wezterm    Copiar config de WezTerm a Windows
#   --clipboard  Crear wrapper de clipboard para OpenCode
# =========================================================

set -euo pipefail

DOTS_DIR="$(cd "$(dirname "$0")" && pwd)"
echo "📁 Repo: $DOTS_DIR"
echo ""

# ── Color helpers ──
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
RED='\033[0;31m'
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
  # Auto-detectar usuario de Windows
  WIN_USER="${WEZTERM_USER:-$(cmd.exe /c "echo %USERNAME%" 2>/dev/null | tr -d '\r' || echo "")}"
  
  if [ -z "$WIN_USER" ]; then
    # Fallback: buscar en /mnt/c/Users/
    WIN_USER=$(ls -1 /mnt/c/Users/ 2>/dev/null | grep -v "Public\|Default\|Default User\|All Users" | head -1)
  fi
  
  if [ -n "$WIN_USER" ]; then
    WEZTERM_DEST="/mnt/c/Users/$WIN_USER/.wezterm.lua"
    if [ -f "$WEZTERM_DEST" ] || [ -L "$WEZTERM_DEST" ]; then
      echo -e "  ${YELLOW}⚠${NC} WezTerm ya existe en: $WEZTERM_DEST"
      echo -e "  ${CYAN}💡${NC} Para actualizar: rm $WEZTERM_DEST && ./install.sh --wezterm"
    else
      cp "$DOTS_DIR/.wezterm.lua" "$WEZTERM_DEST"
      echo -e "  ${GREEN}✅${NC} WezTerm copiado a: $WEZTERM_DEST"
    fi
  else
    echo -e "  ${RED}❌${NC} No se pudo detectar el usuario de Windows"
    echo -e "  ${CYAN}💡${NC} Configurar manualmente: export WEZTERM_USER=tu_usuario"
  fi
fi

# ── Clipboard fix para OpenCode (WSL → Windows) ──
if [[ "${1:-}" == "--clipboard" ]]; then
  WRAPPER_PATH="/usr/local/bin/wl-copy"
  if [ -f "$WRAPPER_PATH" ]; then
    echo -e "  ${YELLOW}⚠${NC} Wrapper ya existe en: $WRAPPER_PATH"
  else
    sudo tee "$WRAPPER_PATH" > /dev/null << 'EOF'
#!/bin/bash
cat - | /mnt/c/Windows/System32/clip.exe
EOF
    sudo chmod +x "$WRAPPER_PATH"
    echo -e "  ${GREEN}✅${NC} Wrapper de clipboard creado en: $WRAPPER_PATH"
    echo -e "  ${CYAN}ℹ${NC} Esto permite que el mouse copy de OpenCode funcione en WSL"
  fi
fi

# ── Mostrar ayuda si no hay flags ──
if [[ $# -eq 0 ]]; then
  echo -e "  ${CYAN}💡${NC} Opciones adicionales:"
  echo -e "     ./install.sh --wezterm    # Copiar config de WezTerm a Windows"
  echo -e "     ./install.sh --clipboard  # Crear wrapper de clipboard para OpenCode"
fi

echo ""
echo -e "${GREEN}✅ Hecho.${NC}"
echo -e "${CYAN}📌${NC} Próximo paso: abrí nvim para que LazyVim instale los plugins"
