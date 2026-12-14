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
#   --herdr      Instalar config de Herdr (app + core) en Linux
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

# ── Herdr (Linux) ──
if [[ "${1:-}" == "--herdr" ]]; then
  HERDR_APP_DIR="${HERDR_APP_DIR:-$HOME/.config/herdr-app}"
  HERDR_CORE_DIR="${HERDR_CORE_DIR:-$HOME/.config/herdr}"

  # Copia src → dest (nunca symlink). Si dest ya existe con otro contenido,
  # se respalda como dest.bak-<timestamp> antes de escribir; si es idéntico,
  # no se toca. Nunca borra archivos del usuario que no estén en el repo.
  install_copy() {
    local src="$1"
    local dest="$2"

    mkdir -p "$(dirname "$dest")"

    if [ -f "$dest" ]; then
      if cmp -s "$src" "$dest"; then
        echo -e "  ${GREEN}✅${NC} Ya está actualizado: $dest"
        return 0
      fi
      local backup="$dest.bak-$(date +%Y%m%d%H%M%S)"
      mv "$dest" "$backup"
      echo -e "  ${YELLOW}⚠${NC} $dest existía con otro contenido → respaldo: $backup"
    fi

    cp "$src" "$dest"
    echo -e "  ${GREEN}✅${NC} Copiado: $dest"
  }

  echo "🖥️ Instalando config de Herdr..."
  echo ""

  # App: copiar todo el contenido de herdr/app/ preservando rutas relativas
  while IFS= read -r -d '' src; do
    rel="${src#"$DOTS_DIR/herdr/app/"}"
    install_copy "$src" "$HERDR_APP_DIR/$rel"
  done < <(find "$DOTS_DIR/herdr/app" -type f -print0)

  echo ""

  # Core: atajos.sh (ejecutable) + config.toml con el placeholder resuelto
  install_copy "$DOTS_DIR/herdr/core/atajos.sh" "$HERDR_CORE_DIR/atajos.sh"
  chmod +x "$HERDR_CORE_DIR/atajos.sh"

  rendered="$(mktemp)"
  sed "s|__HERDR_CONFIG_DIR__|$HERDR_CORE_DIR|g" "$DOTS_DIR/herdr/core/config.toml" > "$rendered"
  install_copy "$rendered" "$HERDR_CORE_DIR/config.toml"
  rm -f "$rendered"

  echo ""
  echo -e "  ${CYAN}💡${NC} Activá el layout en herdr-app con ctrl-shift-l (layout.switch) hasta que se muestre main-custom"
  echo -e "  ${CYAN}💡${NC} Si el server de Herdr está corriendo: herdr server reload-config"
fi

# ── Mostrar ayuda si no hay flags ──
if [[ $# -eq 0 ]]; then
  echo -e "  ${CYAN}💡${NC} Opciones adicionales:"
  echo -e "     ./install.sh --wezterm    # Copiar config de WezTerm a Windows"
  echo -e "     ./install.sh --clipboard  # Crear wrapper de clipboard para OpenCode"
  echo -e "     ./install.sh --herdr      # Instalar config de Herdr (app + core) en Linux"
fi

echo ""
echo -e "${GREEN}✅ Hecho.${NC}"
echo -e "${CYAN}📌${NC} Próximo paso: abrí nvim para que LazyVim instale los plugins"
