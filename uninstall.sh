#!/bin/sh
set -eu

dest="$HOME/.local/share/rex-monitor"
config_file="${REX_CONFIG:-${XDG_CONFIG_HOME:-$HOME/.config}/rex/init.lua}"
config_dir=$(dirname -- "$config_file")

if [ -f "$config_file" ]; then
  tmp=$(mktemp "${TMPDIR:-/tmp}/rex-monitor.XXXXXX")
  awk '
    /^-- >>> rex-monitor$/ { skip=1; next }
    /^-- <<< rex-monitor$/ { skip=0; next }
    !skip { print }
  ' "$config_file" > "$tmp"
  cat "$tmp" > "$config_file"
  rm -f "$tmp"
fi

rm -f "$config_dir/rex-monitor.lua"
rm -rf "$dest"

echo "Uninstalled rex-monitor. Run: rex config check && rex config reload"
