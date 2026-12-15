# Prompt + fastfetch, matching the rest of the desktop.
# Loaded automatically by Fedora's default ~/.bashrc (it sources ~/.bashrc.d/*).
[[ $- == *i* ]] || return

_pink='\[\e[38;2;232;113;138m\]'
_purple='\[\e[38;2;165;139;208m\]'
_reset='\[\e[0m\]'
PS1="${_pink}\u${_reset}${_purple}@\h \w${_reset} \$ "

command -v zoxide >/dev/null 2>&1 && eval "$(zoxide init bash)"

# Show fastfetch once when a kitty window opens
if [[ -n "$KITTY_PID" && "${SHLVL:-1}" -le 1 ]] && command -v fastfetch >/dev/null 2>&1; then
  fastfetch
fi
