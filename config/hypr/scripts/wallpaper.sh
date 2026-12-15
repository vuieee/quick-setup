#!/usr/bin/env bash
# Sets the wallpaper and a matching PNG for the lock screen.
#   wallpaper.sh              restore the last choice (or the first image found)
#   wallpaper.sh /path/img    set and remember a new wallpaper
# Images are searched recursively in ~/Pictures/wallpapers (nord/, gruvbox/, ...).
# Works with swww and its rename, awww.
dir="$HOME/Pictures/wallpapers"
cache="$HOME/.cache/wallpaper"
mkdir -p "$cache"

if [[ -n "${1:-}" ]]; then
  img="$1"; printf '%s\n' "$img" > "$cache/choice"
elif [[ -f "$cache/choice" ]] && [[ -f "$(cat "$cache/choice")" ]]; then
  img="$(cat "$cache/choice")"
else
  img="$(find "$dir" -type f \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' \) 2>/dev/null | sort | head -n1)"
fi

if [[ -z "$img" || ! -f "$img" ]]; then
  notify-send "No wallpaper" "Add images under $dir"
  exit 1
fi

# hyprlock reads this file
if [[ "${img,,}" == *.png ]]; then cp -f "$img" "$cache/current.png"
elif command -v magick >/dev/null 2>&1; then magick "$img" "$cache/current.png"
elif command -v convert >/dev/null 2>&1; then convert "$img" "$cache/current.png"
else cp -f "$img" "$cache/current.png"; fi

if command -v awww-daemon >/dev/null 2>&1; then daemon=awww-daemon; client=awww
else daemon=swww-daemon; client=swww; fi
pgrep -x "$daemon" >/dev/null || { nohup "$daemon" >/dev/null 2>&1 & sleep 1; }
"$client" img "$img" --transition-type none
