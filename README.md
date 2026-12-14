# ferna-dots

Mis dotfiles — ecosistema terminal unificado con paleta **One Dark Pro + pink**, optimizado para WSL2 + WezTerm.

## Paleta ODP+pink

| Rol | Color | Uso |
|-----|-------|-----|
| Background | `#282c34` | Fondo principal |
| Panel | `#21252b` | Paneles flotantes (Telescope, NeoTree, popups) |
| Foreground | `#abb2bf` | Texto principal |
| Blue (primary) | `#61afef` | Session name, funciones, directorios |
| Pink (secondary) | `#ff79c6` | Borders, git untracked, prompts |
| Purple (accent) | `#c678dd` | Window actual, keywords, operadores |
| Red | `#e06c75` | Errores, git branch, deletes |
| Green | `#98c379` | Éxitos, adds, hints |
| Yellow | `#e5c07b` | Warnings, cambios |
| Cyan | `#56b6c2` | Info, links |
| Orange | `#d19a66` | Números, strings |
| Comment | `#5c6370` | Comentarios |

## Stack completo

### Terminal & Shell

| Herramienta | Propósito | Config |
|-------------|-----------|--------|
| **WezTerm** | Terminal en Windows | `.wezterm.lua` (Josep Theme, transparente) |
| **Zsh** | Shell principal | `zsh/.zshrc` |
| **Powerlevel10k** | Prompt theme | `zsh/.p10k.zsh` (ODP+pink) |
| **Oh My Zsh** | Framework zsh | plugins: git, fzf, fzf-tab, zsh-autosuggestions, zsh-syntax-highlighting |
| **Atuin** | Historial mejorado | sync entre máquinas |
| **Zoxide** | cd inteligente | comando `z` |

### Multiplexer & Editor

| Herramienta | Propósito | Config |
|-------------|-----------|--------|
| **Tmux** | Multiplexor de terminal | `tmux/.tmux.conf` (ODP+pink, Alt+g popup) |
| **Neovim** | Editor | `nvim/` (LazyVim + onedarkpro.nvim custom) |
| **OpenCode** | AI agent CLI | `opencode/` (Josep Theme, Engram + SDD) |
| **Herdr** | Multiplexer & workspace de AI agents | `herdr/core/config.toml` (core TUI) + `herdr/app/` (herdr-app desktop) |

### Herramientas CLI (via Homebrew)

| Herramienta | Propósito |
|-------------|-----------|
| **eza** | Reemplazo de `ls` con íconos |
| **bat** | `cat` con syntax highlighting |
| **fd** | `find` mejorado |
| **ripgrep (rg)** | `grep` mejorado |
| **fzf** | Fuzzy finder |
| **lazygit** | Git TUI |
| **fnm** | Node version manager (rápido) |
| **gh** | GitHub CLI |
| **atuin** | Historial shell sync |
| **zoxide** | cd inteligente |
| **jq** | JSON processor |
| **bottom (btm)** | Monitor de sistema |

## Requisitos

### Sistema
- **OS**: Windows 10/11 + WSL2 (Ubuntu 24.04+)
- **Terminal**: [WezTerm](https://wezfurlong.org/wezterm/) (Windows)
- **Fonts**: [Nerd Fonts](https://www.nerdfonts.com/) (JetBrains Mono Nerd Font recomendado)

### Instalación de dependencias en WSL

```bash
# 1. Homebrew (Linux)
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Evaluar Homebrew (agregar al .zshrc si no existe)
eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"

# 2. Herramientas CLI via Homebrew
brew install atuin bat bottom eza fd fnm fzf gh go jq lazygit neovim ripgrep zoxide

# 3. Oh My Zsh
sh -c "$(curl -fsSL https://raw.github.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"

# 4. Powerlevel10k
git clone --depth=1 https://github.com/romkatv/powerlevel10k.git \
  ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k

# 5. Plugins de Oh My Zsh
git clone https://github.com/zsh-users/zsh-autosuggestions \
  ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-autosuggestions

git clone https://github.com/zsh-users/zsh-syntax-highlighting.git \
  ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting

git clone https://github.com/Aloxaf/fzf-tab \
  ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/fzf-tab

# 6. Node.js (via fnm)
fnm install --lts
fnm use lts-latest

# 7. Go (si no se instaló con brew)
# Descargar de https://go.dev/dl/ o via brew
brew install go
```

## Instalación

```bash
# 1. Clonar el repo
git clone https://github.com/JosepFernande/ferna-dots.git ~/ferna-dots
cd ~/ferna-dots

# 2. Instalar dependencias (ver sección Requisitos arriba)

# 3. Crear symlinks
chmod +x install.sh
./install.sh

# 4. WezTerm (Windows, desde WSL)
./install.sh --wezterm

# 5. Fix de clipboard para OpenCode (WSL → Windows)
./install.sh --clipboard

# 6. Primera vez con Neovim
nvim  # LazyVim instala plugins automáticamente

# 7. Configurar Atuin (opcional, para sync de historial)
atuin login
atuin sync

# 8. Herdr (opcional, Linux)
./install.sh --herdr
```

## Fix de clipboard en WSL

### Problema
OpenCode en WSL muestra "Copied to clipboard" pero el texto no llega al clipboard de Windows.

### Causa
- OpenCode usa `wl-copy` (Wayland) para copiar
- WSLg no está corriendo (no hay socket Wayland)
- `wl-copy` falla silenciosamente

### Solución

Dos partes:

1. **WezTerm config** (ya incluido en `.wezterm.lua`):
   ```lua
   config.allow_win32_input_mode = false
   ```
   Esto permite que `Ctrl+Shift+V` funcione para pegar.

2. **Wrapper de wl-copy** (se instala con `./install.sh --clipboard`):
   ```bash
   #!/bin/bash
   cat - | /mnt/c/Windows/System32/clip.exe
   ```
   Este wrapper redirige `wl-copy` a `clip.exe` de Windows.

## Herdr

[Herdr](https://herdr.dev) es el multiplexer & workspace de AI agents del stack: `herdr` core (TUI) + `herdr-app` (desktop). El repo versiona toda la config necesaria para instalarla en Linux (Ubuntu).

### Qué se versiona

| Repo | Destino (Linux) |
|------|-----------------|
| `herdr/app/*` | `~/.config/herdr-app/` — `settings.json`, `keys.json`, `themes/josep.json`, `layouts/main-custom.json`, `backgrounds/wallpaper.jpeg` y los mods `pane-josep` y `workspace-chrome-josep` |
| `herdr/core/config.toml` | `~/.config/herdr/config.toml` — se renderiza al instalar: el placeholder `__HERDR_CONFIG_DIR__` se reemplaza por la ruta absoluta de la config de Herdr |
| `herdr/core/atajos.sh` | `~/.config/herdr/atajos.sh` — cheat sheet de atajos con búsqueda (requiere fzf), se abre con `ctrl+alt+a` |

### Instalación

```bash
./install.sh --herdr
```

Los archivos se **copian** (no se crean symlinks) porque herdr-app reescribe sus propios archivos:

- Si ya existe un archivo con otro contenido, se respalda como `<archivo>.bak-<timestamp>` antes de reemplazarlo.
- Si el archivo destino es idéntico, se deja tal cual.
- Las rutas de destino se pueden sobrescribir con las variables de entorno `HERDR_APP_DIR` y `HERDR_CORE_DIR`.

Después de instalar:

1. En herdr-app, presionar `ctrl-shift-l` hasta que el layout activo sea `main-custom`.
2. Si el server de Herdr está corriendo, ejecutar `herdr server reload-config`.

### No versionado

- Estado de la app: `shared.json`, `window.json`, `view.json`, `installed.json`, telemetry, logs, sockets.
- Mods built-in de herdr-app.
- El mod `token-meter`: depende de un aggregator que corre en WSL y no funciona en Ubuntu, por eso queda excluido del repo.

### Actualizar el repo desde una máquina

Al cambiar la config de herdr-app en una máquina, copiar los archivos modificados de vuelta desde `~/.config/herdr-app/` hacia `herdr/app/` en el repo. Nunca copiar `shared.json` ni nada del mod `token-meter`.

### Tests

```bash
bash tests/herdr-install.test.sh
bash tests/herdr-atajos.test.sh
```

## Keybindings principales

### Tmux

| Combo | Acción |
|-------|--------|
| `Alt+h/j/k/l` | Navegar entre paneles |
| `Alt+H/L` | Navegar entre ventanas |
| `Alt+n/v` | Split vertical/horizontal |
| `Alt+w` | Nueva ventana |
| `Alt+z` | Zoom pane (toggle) |
| `Alt+g` | Popup flotante (scratch session) |
| `Alt+r` + `H/J/K/L` | Resize pane |
| `Alt+[` | Copy mode |
| `Alt+]` | Paste |
| `Alt+q` | Matar pane |
| `Alt+Q` | Matar ventana |

### Neovim (LazyVim defaults)

| Combo | Acción |
|-------|--------|
| `<leader>ff` | Find files (Telescope) |
| `<leader>fg` | Live grep |
| `<leader>fr` | Find recent files |
| `<leader>e` | File explorer (NeoTree) |
| `<leader>sg` | Search and replace |
| `<leader>sk` | Which-key (ver todos los keymaps) |
| `<leader>ss` | Search in current file |
| `gd` | Go to definition |
| `gr` | Go to references |
| `K` | Hover documentation |
| `<leader>ca` | Code action |
| `<leader>cr` | Rename symbol |

### Zsh

| Combo | Acción |
|-------|--------|
| `Ctrl+R` | Búsqueda en historial (fzf + atuin) |
| `Ctrl+F` | Aceptar autosugerencia |
| `z <dir>` | cd inteligente (zoxide) |
| `Alt+C` | cd con fuzzy finder |
| `Tab` | Autocompletado con icons (fzf-tab) |

### Aliases

| Alias | Comando |
|-------|---------|
| `ls` | `eza --icons --group-directories-first` |
| `ll` | `eza -lah --icons --group-directories-first` |
| `tree` | `eza --tree --icons` |
| `cat` | `bat` |
| `vim` | `nvim` |
| `c` | `clear` |

## Estructura

```
ferna-dots/
├── .wezterm.lua              # WezTerm (Windows) - Josep Theme ODP+pink
├── zsh/
│   ├── .zshrc                # Shell config + FZF + plugins + aliases
│   └── .p10k.zsh             # Powerlevel10k theme (ODP+pink)
├── tmux/
│   └── .tmux.conf            # Tmux config + ODP+pink theme + keybindings
├── nvim/
│   ├── lua/
│   │   ├── config/
│   │   │   ├── lazy.lua      # LazyVim setup + extras (langs, formatting, linting)
│   │   │   ├── options.lua   # Opciones de Neovim
│   │   │   ├── keymaps.lua   # Keymaps custom
│   │   │   └── autocmds.lua  # Autocomandos
│   │   └── plugins/
│   │       ├── theme.lua     # OneDarkPro custom (ODP+pink, transparente)
│   │       └── langs.lua     # Language extras
│   ├── lazy-lock.json        # Plugin versions (lockfile)
│   └── lazyvim.json          # LazyVim config
├── opencode/
│   ├── themes/
│   │   └── josep.json        # OpenCode theme (ODP+pink, transparente)
│   ├── skills/               # SDD workflow skills
│   ├── commands/             # Custom commands
│   └── plugins/              # TypeScript plugins (Engram, etc.)
├── herdr/
│   ├── app/                  # herdr-app (desktop): settings, keys, theme josep, layout main-custom, wallpaper, mods
│   └── core/
│       ├── config.toml       # Herdr core (TUI) para Linux (placeholder __HERDR_CONFIG_DIR__)
│       └── atajos.sh         # Cheat sheet de atajos con búsqueda (fzf, ctrl+alt+a)
├── tests/                    # Tests bash de install.sh (--herdr)
├── .gitconfig                # Git config global
├── .gitignore
├── install.sh                # Instalador de symlinks (flags: --wezterm, --clipboard, --herdr)
└── README.md
```

## Personalización

### Cambiar la paleta

Todos los componentes usan la misma paleta ODP+pink. Para modificarla:

1. Editar los colores en cada archivo de config
2. Los colores están definidos como variables al inicio de cada sección
3. Buscar por `#282c34`, `#ff79c6`, etc.

### Agregar lenguajes a Neovim

En `nvim/lua/config/lazy.lua`, agregar extras:

```lua
{ import = "lazyvim.plugins.extras.lang.rust" },
{ import = "lazyvim.plugins.extras.lang.docker" },
{ import = "lazyvim.plugins.extras.lang.json" },
```

### Agregar plugins a Oh My Zsh

En `zsh/.zshrc`, editar la sección de plugins:

```bash
plugins=(
  git
  fzf
  fzf-tab
  zsh-autosuggestions
  zsh-syntax-highlighting
  # Agregar más plugins aquí
)
```

### Configurar Atuin en otra máquina

```bash
# Login (primera vez)
atuin login

# Sync historial
atuin sync

# Importar historial existente
atuin import auto
```

## Troubleshooting

### WezTerm no pega con Ctrl+Shift+V

Verificar que `allow_win32_input_mode = false` esté en `.wezterm.lua`.

### OpenCode no copia al clipboard

Ejecutar `./install.sh --clipboard` para crear el wrapper de wl-copy.

### Neovim no carga el tema

Ejecutar `:Lazy sync` dentro de nvim para asegurar que onedarkpro.nvim está instalado.

### Tmux no muestra colores correctos

Verificar que el terminal soporte truecolor:
```bash
echo $TERM  # Debería ser tmux-256color
```

### Homebrew no se encuentra

Agregar al `.zshrc`:
```bash
eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
```

### Powerlevel10k no muestra íconos

Instalar una Nerd Font y configurarla en WezTerm:
```lua
config.font = wezterm.font_with_fallback({
  'JetBrains Mono',
  'Nerd Fonts'
})
```

## Screenshots

<!-- TODO: Agregar screenshots del stack completo -->

## Licencia

MIT
