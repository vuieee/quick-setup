#!/usr/bin/env bash
# Open a system app in a floating window.
# usage: open-tui.sh <nmtui|bluetui|wiremix>
# Falls back to a GUI app if the TUI isn't installed.
export PATH="$HOME/.cargo/bin:$HOME/.local/bin:$PATH"
app="${1:?usage: open-tui.sh <nmtui|bluetui|wiremix>}"

case "$app" in
  bluetui) fallback="blueman-manager" ;;
  wiremix) fallback="pavucontrol" ;;
  *)       fallback="" ;;
esac

rule="[float;size 70% 70%;center]"
if path="$(command -v "$app")"; then
  hyprctl dispatch exec "$rule kitty --title $app -e $path"
elif [[ -n "$fallback" ]] && path="$(command -v "$fallback")"; then
  hyprctl dispatch exec "$rule $path"
else
  notify-send "Not installed" "$app (rerun install.sh or install it manually)"
fi
