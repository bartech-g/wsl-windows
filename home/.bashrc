# ~/.bashrc: read by interactive bash shells.
# Machine-specific settings and secrets belong in ~/.bashrc.local (not tracked).

case $- in
*i*) ;;
*) return ;;
esac

# --- history and shell options ---
HISTCONTROL=ignoreboth
HISTSIZE=1000
HISTFILESIZE=2000
shopt -s histappend
shopt -s checkwinsize

# --- PATH ---
# Add a directory only if it exists and is not on PATH yet.
path_prepend() {
  case ":$PATH:" in
  *":$1:"*) ;;
  *) [ -d "$1" ] && PATH="$1:$PATH" ;;
  esac
}
path_append() {
  case ":$PATH:" in
  *":$1:"*) ;;
  *) [ -d "$1" ] && PATH="$PATH:$1" ;;
  esac
}

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && . "$NVM_DIR/bash_completion"

export BUN_INSTALL="$HOME/.bun"
path_prepend "$BUN_INSTALL/bin"
path_prepend "$HOME/.local/bin"
path_append "$HOME/.local/opt/go/bin"
path_append "$HOME/go/bin"

# WSL: make the Windows `code` command available if it is not already.
if [ -n "$WSL_DISTRO_NAME" ] && ! command -v code >/dev/null; then
  for dir in /mnt/c/Users/*/AppData/Local/Programs/"Microsoft VS Code"/bin; do
    path_append "$dir"
  done
  unset dir
fi
export PATH
unset -f path_prepend path_append

# --- prompt ---
# Plain fallback, replaced by starship when it is installed.
PS1='\[\033[01;32m\]\u@\h\[\033[00m\]:\[\033[01;34m\]\w\[\033[00m\]\n\$ '
command -v starship >/dev/null && eval "$(starship init bash)"

# --- completion ---
if ! shopt -oq posix; then
  if [ -f /usr/share/bash-completion/bash_completion ]; then
    . /usr/share/bash-completion/bash_completion
  elif [ -f /etc/bash_completion ]; then
    . /etc/bash_completion
  fi
fi
bind 'set completion-ignore-case on'
bind 'set show-all-if-ambiguous on'

# --- fzf (Tokyo Night colors) ---
[ -f /usr/share/doc/fzf/examples/key-bindings.bash ] && . /usr/share/doc/fzf/examples/key-bindings.bash
export FZF_DEFAULT_OPTS='--height 40% --layout=reverse --border
  --color=fg:#c0caf5,bg:#1a1b26,hl:#bb9af7,fg+:#c0caf5,bg+:#283457,hl+:#7dcfff
  --color=info:#7aa2f7,prompt:#7dcfff,pointer:#f7768e,marker:#9ece6a,spinner:#bb9af7,header:#565f89'

# --- aliases ---
[ -x /usr/bin/dircolors ] && eval "$(dircolors -b)"
alias ls='ls --color=auto'
alias l='ls -la'
if command -v eza >/dev/null; then
  alias ls='eza --icons --group-directories-first'
  alias ll='eza -l --icons --git --group-directories-first'
  alias tree='eza --tree --icons'
fi

# Debian names these binaries batcat and fdfind; install.sh links the usual names.
export BAT_THEME="base16"
command -v bat >/dev/null && alias cat='bat --paging=never'

[ -f ~/.bash_aliases ] && . ~/.bash_aliases
[ -f ~/.bashrc.local ] && . ~/.bashrc.local
true
