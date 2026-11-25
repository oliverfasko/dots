#
# ~/.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

set -o vi
export EDITOR=nvim
export VISUAL=nvim

#alias ls='ls --color=auto'
#alias grep='grep --color=auto'

# bash history with fzf
__fzf_history() {
  local cmd
  cmd=$(history | tac | awk '{
      s=$0; sub(/^[[:space:]]*[0-9]+[[:space:]]+/, "", s);
      if (!seen[s]++) print $0
    }' | fzf --tiebreak=index --query="$READLINE_LINE" --height=80% --margin=10%,20% --layout=reverse | \
    sed 's/^[[:space:]]*[0-9]\+[[:space:]]*//')

  if [ -n "$cmd" ]; then
    READLINE_LINE="$cmd"
    READLINE_POINT=${#READLINE_LINE}
  fi
}
bind -x '"\C-r": __fzf_history'

#PS1='\[\033[1;36m\]\u\[\033[1;31m\]@\[\033[1;32m\]\h:\[\033[1;35m\]\w\[\033[1;31m\]\$\[\033[0m\] '
#PS1='\[\033[38;2;184;187;38m\]\u\[\033[0m\]@\[\033[38;2;254;128;25m\]\h\[\033[0m\]:\[\033[38;2;137;180;250m\]\w\[\033[0m\]\[\033[38;2;251;57;52m\]\$ \[\033[0m\]'
__git_branch() {
    git rev-parse --abbrev-ref HEAD 2>/dev/null | sed 's/^/ (/;s/$/)/'
}
PS1='\[\e[34m\]\w\[\e[0m\]\[\e[33m\]$(__git_branch)\[\e[0m\] \$ '

export MANPAGER="bat -plman"
export PATH="$HOME/.local/bin:$PATH"

# aliases
alias ..='cd ..'
alias cd..='cd ..'

alias ls='lsd'
alias ll='lsd -l'
alias la='lsd -A'
alias lla='lsd -lA'

alias update='yay -Syu'

alias cat='bat'
alias grep='batgrep'

alias v="nvim"
alias vs='nvim $(fzf -m --preview="bat --color=always {}")'

fetchit
echo ""
source ~/.color
source -- ~/.local/share/blesh/ble.sh


ble-bind -m vi_imap -x 'C-r' __fzf_history
ble-bind -m vi_nmap -x 'C-r' __fzf_history
ble-bind -m emacs   -x 'C-r' __fzf_history
