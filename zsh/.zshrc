# =========================================================
# TMUX AUTO START
# =========================================================
if [[ -z "$TMUX" ]] && [[ -t 1 ]]; then
    exec tmux
fi
# =========================================================
# POWERLEVEL10K - Instant Prompt (DEBE ir primero)
# =========================================================
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi
typeset -g POWERLEVEL9K_INSTANT_PROMPT=quiet
# =========================================================
# OH MY ZSH
# =========================================================
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="powerlevel10k/powerlevel10k"
# =========================================================
# TERM XTERM
# =========================================================
export TERM=xterm-256color
export COLORTERM=truecolor
# =========================================================
# HOMEBREW
# =========================================================
if command -v brew >/dev/null 2>&1; then
  eval "$(brew shellenv)"
elif [[ -f /home/linuxbrew/.linuxbrew/bin/brew ]]; then
  eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
elif [[ -f /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi
# =========================================================
# PATH
# =========================================================
export PATH="$HOME/.local/bin:$HOME/.opencode/bin:$HOME/.cargo/bin:$HOME/.bun/bin:$PATH"
# =========================================================
# EDITOR
# =========================================================
export EDITOR="nvim"
export VISUAL="nvim"
# =========================================================
# HISTORY
# =========================================================
HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt append_history
setopt share_history
setopt inc_append_history
setopt hist_ignore_dups
# =========================================================
# AUTOSUGGESTIONS
# =========================================================
ZSH_AUTOSUGGEST_USE_ASYNC=true
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=#6a7180"
# =========================================================
# PLUGINS
# =========================================================
plugins=(
  git
  fzf
  fzf-tab
  zsh-autosuggestions
  zsh-syntax-highlighting
)
source $ZSH/oh-my-zsh.sh
unalias gga 2>/dev/null

# =========================================================
# FZF
# =========================================================
export FZF_DEFAULT_COMMAND="fd --hidden --strip-cwd-prefix --exclude .git"
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_ALT_C_COMMAND="fd --type=d --hidden --strip-cwd-prefix --exclude .git"
[[ -f ~/.fzf.zsh ]] && source ~/.fzf.zsh
# =========================================================
# FZF palette (aligned with your wezterm theme)
# =========================================================
export FZF_DEFAULT_OPTS="
  --height=60%
  --layout=reverse
  --border=rounded
  --info=inline-right
  --color=bg:#282c34,bg+:#21252b,fg:#abb2bf,fg+:#e5e9f0
  --color=hl:#61afef,hl+:#61afef
  --color=prompt:#e5c07b,pointer:#e06c75,marker:#c678dd,spinner:#56b6c2
"
# =========================================================
# ZOXIDE
# =========================================================
eval "$(zoxide init zsh)"
# =========================================================
# ATUIN
# =========================================================
if command -v atuin >/dev/null 2>&1; then
  eval "$(atuin init zsh)" 2>/dev/null
fi
# =========================================================
# COMPLETION
# =========================================================
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
# =========================================================
# KEYBINDS
# =========================================================
bindkey '^R' fzf-history-widget
bindkey '^F' autosuggest-accept
bindkey "^?" backward-delete-char

# =========================================================
# ALIASES
# =========================================================
alias ls='eza --icons --group-directories-first'
alias ll='eza -lah --icons --group-directories-first'
alias tree='eza --tree --icons'
alias cat='bat'
alias vim='nvim'
alias c='clear'

# =========================================================
# FNM
# =========================================================
if command -v fnm >/dev/null 2>&1; then
    eval "$(XDG_RUNTIME_DIR="$HOME/.local/share" fnm env --use-on-cd --shell zsh)"
fi

# =========================================================
# GOPATH
# =========================================================
export GOPATH=$HOME/go
if command -v go >/dev/null 2>&1; then
  export GOROOT=$(go env GOROOT 2>/dev/null)
else
  [ -d /usr/local/go ] && export GOROOT=/usr/local/go
fi
export PATH=$GOPATH/bin:${GOROOT:+$GOROOT/bin}:$PATH
# =========================================================
# POWERLEVEL10K - Config (DEBE ir al final)
# =========================================================
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh
# =========================================================
# pnpm
# =========================================================
export PNPM_HOME="$HOME/.local/share/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME/bin:"*) ;;
  *) export PATH="$PNPM_HOME/bin:$PATH" ;;
esac

