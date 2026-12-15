#!/usr/bin/env bash
# Rofi keybind cheatsheet (Super + F1).
# Reads every "bind... = MODS, KEY, ... # description" line from hyprland.conf.
# Press the shortcut again (or Esc) to close.
pkill -x rofi && exit 0

cfg="${XDG_CONFIG_HOME:-$HOME/.config}"
conf="$cfg/hypr/hyprland.conf"

mapfile -t rows < <(
  awk '
    /^[[:space:]]*bind[a-z]*[[:space:]]*=/ && /#/ {
      desc = $0; sub(/^[^#]*#[[:space:]]*/, "", desc)
      body = $0; sub(/^[^=]*=[[:space:]]*/, "", body); sub(/[[:space:]]*#.*$/, "", body)
      split(body, p, ",")
      mods = p[1]; key = p[2]
      gsub(/^[ \t]+|[ \t]+$/, "", mods)
      gsub(/^[ \t]+|[ \t]+$/, "", key)
      gsub(/\$mod/, "SUPER", mods)
      gsub(/[ \t]+/, " + ", mods)
      combo = (mods == "") ? key : mods " + " key
      printf "%-28s %s\n", combo, desc
    }' "$conf"
)

if ((${#rows[@]} == 0)); then
  notify-send "Cheatsheet" "No documented binds found in $conf"
  exit 1
fi

printf '%s\n' "${rows[@]}" | rofi -dmenu -i -no-custom \
  -p "Keybinds" \
  -mesg "Super + F1 or Esc to close" \
  -theme "$cfg/rofi/cheatsheet.rasi"
