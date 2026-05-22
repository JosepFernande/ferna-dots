# ferna-dots

Mis dotfiles — configuración portable para mi terminal.

## Stack

| Herramienta | Config |
|-------------|--------|
| **WezTerm** | Windows terminal con Acrylic + fondo samurai, Kanagawa colors |
| **Zsh** | Oh My Zsh + Powerlevel10k + fzf + zoxide + fnm |
| **Tmux** | Kanagawa Dragon theme, navegación Ctrl+hjkl, TPM plugins |
| **Neovim** | LazyVim + kanagawa + gentleman-kanagawa-blur |
| **OpenCode** | AI agent con Engram + SDD workflow |
| **Git** | Config global |

## Instalación

```bash
# 1. Clonar el repo
git clone https://github.com/<TU_USER>/ferna-dots.git ~/ferna-dots

# 2. Crear los symlinks
cd ~/ferna-dots
chmod +x install.sh
./install.sh

# 3. Para WezTerm (en WSL):
./install.sh --wezterm

# 4. Abrí tmux y presioná prefix + I (capital I)
#    para instalar los plugins de TPM
```

## Estructura

```
ferna-dots/
├── .wezterm.lua          # WezTerm (Windows)
├── zsh/
│   ├── .zshrc
│   └── .p10k.zsh
├── tmux/
│   └── .tmux.conf
├── nvim/                  # Neovim / LazyVim
├── opencode/              # OpenCode AI config
├── .gitconfig
├── .gitignore
├── install.sh
└── README.md
```
