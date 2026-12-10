# ─────────────────────────────────────────────────────────────
#  Aurora Linux · bashrc
# ─────────────────────────────────────────────────────────────
[[ $- != *i* ]] && return

# Historial
HISTSIZE=10000
HISTFILESIZE=20000
HISTCONTROL=ignoreboth
shopt -s histappend checkwinsize

# Prompt
PS1='\[\e[38;5;51m\]\u\[\e[0m\]@\[\e[38;5;141m\]\h\[\e[0m\] \[\e[38;5;245m\]\w\[\e[0m\] ❯ '

# Aliases
alias ls='ls --color=auto'
alias ll='ls -lah --group-directories-first'
alias la='ls -A --color=auto'
alias grep='grep --color=auto'
alias ff='fastfetch'
alias hypr='nano ~/.config/hypr/hyprland.conf'
alias waybar-restart='pkill waybar; waybar >/dev/null 2>&1 &'
alias update='sudo pacman -Syu'

# Saludo de bienvenida (solo en kitty)
if [[ -z ${AURORA_WELCOME:-} && -n ${KITTY_WINDOW_ID:-} ]]; then
    export AURORA_WELCOME=1
    command -v fastfetch >/dev/null && fastfetch
fi
