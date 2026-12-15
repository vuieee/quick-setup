#!/usr/bin/env bash
# Days since the root filesystem was created (install age).
birth="$(stat -c %W / 2>/dev/null)"
if [[ "$birth" =~ ^[0-9]+$ ]] && ((birth > 0)); then
  echo "$(( ($(date +%s) - birth) / 86400 )) days"
else
  echo "n/a"
fi
