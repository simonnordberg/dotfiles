# --- Zinit bootstrap ---
ZINIT_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/zinit/zinit.git"
if [[ ! -d "$ZINIT_HOME" ]]; then
  mkdir -p "$(dirname "$ZINIT_HOME")"
  git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
fi
source "$ZINIT_HOME/zinit.zsh"

# --- Custom completions ---
fpath=($HOME/.zsh/completions $fpath)

# --- Plugins ---
zinit wait lucid light-mode for \
  atinit"zicompinit; zicdreplay" zsh-users/zsh-syntax-highlighting \
  zsh-users/zsh-autosuggestions \
  zsh-users/zsh-completions

# --- Completion ---
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' menu select

# --- History ---
HISTFILE=~/.zsh_history
HISTSIZE=50000
SAVEHIST=50000
setopt SHARE_HISTORY
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_SAVE_NO_DUPS
setopt HIST_REDUCE_BLANKS
setopt APPEND_HISTORY

# --- Navigation ---
setopt AUTO_CD
setopt NO_BEEP
bindkey -v
export KEYTIMEOUT=1

# --- fzf ---
if command -v fzf &>/dev/null; then
  source <(fzf --zsh)
  export FZF_DEFAULT_OPTS='--bind "ctrl-j:down,ctrl-k:up" --color=bg+:#49483E,bg:#272822,fg:#F8F8F2,fg+:#F8F8F2,hl:#F92672,hl+:#F92672,info:#A6E22E,marker:#A6E22E,pointer:#66D9EF,prompt:#66D9EF,spinner:#AE81FF,header:#75715E'
fi

# --- PATH ---
path=("$HOME/.cargo/bin" "$HOME/.local/bin" "$HOME/.local/share/fnm" "$HOME/.claude/bin" $path)
typeset -U path

# --- Environment ---
export EDITOR=nvim
export VISUAL=nvim
export SDL_VIDEODRIVER=wayland,x11

# 1Password SSH agent
if [[ -S "$HOME/.1password/agent.sock" ]]; then
  export SSH_AUTH_SOCK="$HOME/.1password/agent.sock"
fi

# 1Password CLI: default to the Business account. For Families, pass
# --account simonnordberg.1password.com.
export OP_ACCOUNT=hackerman.1password.eu

# --- Go ---
if command -v go &>/dev/null; then
  export GOPATH="$HOME/go"
  path=("$GOPATH/bin" $path)
fi

# --- pyenv ---
if [[ -d "$HOME/.pyenv" ]]; then
  export PYENV_ROOT="$HOME/.pyenv"
  path=("$PYENV_ROOT/bin" $path)
  eval "$(pyenv init -)"
fi

# --- fnm ---
if command -v fnm &>/dev/null; then
  eval "$(fnm env --use-on-cd)"
fi

# --- Aliases ---
alias open='xdg-open'
# --- Functions ---

# Claude Code: auto-launch in tmux session
cl() {
  local model='claude-opus-5-5'
  local effort='medium'
  if [[ -n "$TMUX" ]]; then
    command claude --model "${model}" --effort "${effort}" "$@"
  else
    local session="claude-$$"
    tmux new-session -s "$session" -d "claude --model '${model}' --effort '${effort}' $*; zsh" 2>/dev/null
    tmux attach-session -t "$session"
  fi
}
# Spec chain: open the slug's worktree for a repo in Claude (see ~/code/agent-config/HANDBOOK.md)
work() { # work <slug> [repo]
  local dir plans
  dir=$(wt create "$@") || return 1
  plans=$(cd "$dir" && wt ctx | sed -n 's/^plans=//p')
  (cd "$dir" && cl --add-dir "$plans")
}
# Yazi wrapper: cd to navigated directory on exit
y() {
  local tmp
  tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
  yazi "$@" --cwd-file="$tmp"
  if cwd="$(cat -- "$tmp")" && [[ -n "$cwd" && "$cwd" != "$PWD" ]]; then
    builtin cd -- "$cwd"
  fi
  rm -f -- "$tmp"
}

wsudo() {
  sudo -E env \
    WAYLAND_DISPLAY="$WAYLAND_DISPLAY" \
    XDG_RUNTIME_DIR="$XDG_RUNTIME_DIR" \
    DISPLAY="$DISPLAY" \
    XAUTHORITY="$XAUTHORITY" \
    "$@"
}

# --- Local env ---
[[ -f "$HOME/.env" ]] && source "$HOME/.env"

# --- Prompt ---
if command -v starship &>/dev/null; then
  eval "$(starship init zsh)"
fi
