#!/usr/bin/env bash
set -u

INTERNAL="eDP-1"

# Find the first connected HDMI or DisplayPort output (excluding eDP/LVDS)
EXTERNAL=$(xrandr --query | awk '/^(HDMI|DP)-[A-Za-z0-9-]+ connected/ {print $1; exit}')

notify() {
  local title="$1"
  local body="$2"
  if command -v notify-send >/dev/null 2>&1; then
    notify-send -a "Display Mirror" "$title" "$body"
  fi
  printf '%s: %s\n' "$title" "$body"
}

if [ -z "$EXTERNAL" ]; then
  notify "No External Display" "No connected HDMI or DP output found."
  exit 1
fi

# Extract the highest resolution (first WxH mode listed under the external output)
MAX_RES=$(xrandr --query | awk -v out="$EXTERNAL" '
  $0 ~ "^" out " " { found=1; next }
  found && /^[[:space:]]+[0-9]+x[0-9]+/ {
    split($1, a, "x");
    area = a[1] * a[2];
    if (area > best_area) { best_area = area; best_res = $1; }
  }
  found && /^[^[:space:]]/ { exit }
  END { if (best_res != "") print best_res }
')

if [ -z "$MAX_RES" ]; then
  # Fallback to --auto if no explicit resolution line was parsed
  xrandr --output "$INTERNAL" --auto --output "$EXTERNAL" --auto --same-as "$INTERNAL"
  notify "Mirror Active" "Mirrored $INTERNAL -> $EXTERNAL (auto)"
  exit 0
fi

# Apply highest resolution supported by the external output and mirror eDP-1
if xrandr --output "$EXTERNAL" --mode "$MAX_RES" --output "$INTERNAL" --mode "$MAX_RES" --same-as "$EXTERNAL" 2>/dev/null; then
  notify "Mirror Active" "$INTERNAL <-> $EXTERNAL at $MAX_RES"
else
  # If eDP-1 does not support MAX_RES natively, keep eDP-1 at its preferred/current mode
  xrandr --output "$EXTERNAL" --mode "$MAX_RES" --output "$INTERNAL" --auto --same-as "$EXTERNAL"
  notify "Mirror Active" "$EXTERNAL at $MAX_RES ($INTERNAL on auto)"
fi
