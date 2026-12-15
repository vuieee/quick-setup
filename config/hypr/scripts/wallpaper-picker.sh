#!/usr/bin/env bash
# Rofi wallpaper picker (Super + W). Type a folder name (nord, gruvbox, lain...) to filter.
dir="$HOME/Pictures/wallpapers"
cfg="${XDG_CONFIG_HOME:-$HOME/.config}"

choice="$(cd "$dir" 2>/dev/null && find . -type f \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' \) \
  | sed 's|^\./||' | sort \
  | rofi -dmenu -i -no-custom -p "Wallpaper" -mesg "Type to filter by folder or name" -theme "$cfg/rofi/cheatsheet.rasi")"

[[ -n "$choice" ]] && "$cfg/hypr/scripts/wallpaper.sh" "$dir/$choice"
