# Interactive zsh configuration shared by macOS and Linux.
[[ -o interactive ]] || return

# History
HISTFILE="$HOME/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000
setopt APPEND_HISTORY SHARE_HISTORY HIST_IGNORE_SPACE HIST_IGNORE_ALL_DUPS
setopt HIST_SAVE_NO_DUPS HIST_FIND_NO_DUPS

# Editing and completion
bindkey -e
bindkey '^P' history-search-backward
bindkey '^N' history-search-forward
[[ -d "$HOME/.grok/completions/zsh" ]] && fpath=("$HOME/.grok/completions/zsh" $fpath)
[[ -d "$BUN_INSTALL" ]] && fpath=("$BUN_INSTALL" $fpath)

ZSH_CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
mkdir -p "$ZSH_CACHE_DIR"
autoload -Uz compinit
compinit -d "$ZSH_CACHE_DIR/zcompdump"
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' menu select
zstyle ':completion:*' group-name ''

# Carapace supplies command and argument completions.
if (( $+commands[carapace] )); then
  export CARAPACE_BRIDGES='zsh,fish,bash,inshellisense'
  zstyle ':completion:*' format $'\e[2;37mCompleting %d\e[m'
  source <(carapace _carapace)
fi

# fzf supplies file and directory pickers. Atuin owns Ctrl-R.
if (( $+commands[fzf] )); then
  FZF_DEFAULT_OPTS='--height 40% --layout=reverse --border --info=inline'
  FZF_CTRL_R_COMMAND= source <(fzf --zsh)
fi

# Directory jumping and searchable command history.
(( $+commands[zoxide] )) && eval "$(zoxide init zsh)"
(( $+commands[atuin] )) && eval "$(atuin init zsh --disable-up-arrow)"

# Starship is the only prompt renderer.
(( $+commands[starship] )) && eval "$(starship init zsh)"

# Keep existing development environments available where installed.
if [[ -s "$HOME/.wasmer/wasmer.sh" ]]; then
  export WASMER_DIR="$HOME/.wasmer"
  source "$WASMER_DIR/wasmer.sh"
fi
if [[ -x "$HOME/anaconda3/bin/conda" ]]; then
  __conda_setup="$("$HOME/anaconda3/bin/conda" shell.zsh hook 2>/dev/null)"
  if [[ $? -eq 0 ]]; then
    eval "$__conda_setup"
  elif [[ -f "$HOME/anaconda3/etc/profile.d/conda.sh" ]]; then
    source "$HOME/anaconda3/etc/profile.d/conda.sh"
  else
    path=("$HOME/anaconda3/bin" $path)
  fi
  unset __conda_setup
fi
[[ -f "$HOME/google-cloud-sdk/completion.zsh.inc" ]] && source "$HOME/google-cloud-sdk/completion.zsh.inc"

# eza emits clickable OSC 8 file links on local macOS Rex sessions.
if (( $+commands[eza] )); then
  if [[ "$OSTYPE" == darwin* ]]; then
    alias ls='eza --hyperlink=auto'
    alias ll='eza --long --header --hyperlink=auto'
    alias la='eza --all --hyperlink=auto'
  else
    alias ls='eza'
    alias ll='eza --long --header'
    alias la='eza --all'
  fi
else
  alias ls='ls -G'
  alias ll='ls -lah'
  alias la='ls -A'
fi

# Optional Homebrew plugins; syntax highlighting loads after autosuggestions.
BREW_PREFIX="${HOMEBREW_PREFIX:-}"
if [[ -z "$BREW_PREFIX" ]]; then
  [[ -d /opt/homebrew/share ]] && BREW_PREFIX=/opt/homebrew
  [[ -z "$BREW_PREFIX" && -d /home/linuxbrew/.linuxbrew/share ]] && BREW_PREFIX=/home/linuxbrew/.linuxbrew
  [[ -z "$BREW_PREFIX" && -d /usr/local/share ]] && BREW_PREFIX=/usr/local
fi
if [[ -n "$BREW_PREFIX" && -r "$BREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh" ]]; then
  source "$BREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
fi
if [[ -n "$BREW_PREFIX" && -r "$BREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]]; then
  source "$BREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
fi

# Collapse submitted prompts to a green marker while retaining the full active prompt.
if (( $+commands[starship] )); then
  typeset -g _STARSHIP_FULL_PROMPT="$PROMPT"
  typeset -g _STARSHIP_FULL_RPROMPT="$RPROMPT"
  function _starship_transient_prompt_finish() {
    PROMPT='%F{green}❯%f '
    RPROMPT=''
    zle reset-prompt && zle -R
  }
  function _starship_transient_prompt_restore() {
    PROMPT="$_STARSHIP_FULL_PROMPT"
    RPROMPT="$_STARSHIP_FULL_RPROMPT"
  }
  autoload -Uz add-zle-hook-widget add-zsh-hook
  add-zle-hook-widget zle-line-finish _starship_transient_prompt_finish
  add-zsh-hook precmd _starship_transient_prompt_restore
fi
