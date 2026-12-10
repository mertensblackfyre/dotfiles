# ~/.bashrc

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

# ── Environment ──────────────────────────────────────────
export PATH="$PATH:/usr/local/go/bin:$HOME/.local/bin"
export MOZ_ENABLE_WAYLAND=1
export CLICOLOR=1

# ── History and shell options ────────────────────────────
HISTCONTROL=ignoreboth
HISTSIZE=1000
HISTFILESIZE=2000
shopt -s histappend
shopt -s checkwinsize
bind 'set enable-bracketed-paste off'

# ── Prompt ───────────────────────────────────────────────
if [ -z "${debian_chroot:-}" ] && [ -r /etc/debian_chroot ]; then
    debian_chroot=$(cat /etc/debian_chroot)
fi

# Show only the last 2 folders of the path
PROMPT_DIRTRIM=2

# Colors (\[ \] keeps line wrapping correct)
teal='\[\e[38;2;12;183;175m\]'
gray='\[\e[38;2;130;130;130m\]'
reset='\[\e[0m\]'

PS1="\${debian_chroot:+(\$debian_chroot) }${gray}\u@\h ${teal}\w ❯${reset} "
unset teal gray reset

# ── Colors for commands ──────────────────────────────────
[ -x /usr/bin/lesspipe ] && eval "$(SHELL=/bin/sh lesspipe)"

if [ -x /usr/bin/dircolors ]; then
    test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
    alias fgrep='fgrep --color=auto'
    alias egrep='egrep --color=auto'
fi

# ── Aliases ──────────────────────────────────────────────
alias ls='ls --color=auto'
alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'
alias grep='grep --color=auto'
alias vim='nvim'

alias reswifi='sudo systemctl restart NetworkManager'
alias nn='fastfetch'
alias rr='reboot'
alias sss='shutdown -P now'

[ -f ~/.bash_aliases ] && . ~/.bash_aliases

# ── Completion ───────────────────────────────────────────
if ! shopt -oq posix; then
    if [ -f /usr/share/bash-completion/bash_completion ]; then
        . /usr/share/bash-completion/bash_completion
    elif [ -f /etc/bash_completion ]; then
        . /etc/bash_completion
    fi
fi
