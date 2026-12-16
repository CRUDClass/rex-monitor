#!/bin/sh
set -eu

here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
if [ -x "$here/bin/rex-monitor" ]; then
  src_bin="$here/bin/rex-monitor"
  src_lua="$here/lua/rex-monitor.lua"
elif [ -x "$here/rex-monitor" ]; then
  src_bin="$here/rex-monitor"
  src_lua="$here/rex-monitor.lua"
else
  echo "rex-monitor binary not found. Run make build first." >&2
  exit 1
fi

if [ "$(uname -s)" != "Darwin" ]; then
  echo "rex-monitor currently supports macOS only." >&2
  exit 1
fi

dest="$HOME/.local/share/rex-monitor"
config_file="${REX_CONFIG:-${XDG_CONFIG_HOME:-$HOME/.config}/rex/init.lua}"
config_dir=$(dirname -- "$config_file")

mkdir -p "$dest/bin" "$config_dir"
install -m 755 "$src_bin" "$dest/bin/rex-monitor"
install -m 644 "$src_lua" "$config_dir/rex-monitor.lua"
for notice in LICENSE NOTICE.md THIRD_PARTY_NOTICES.md; do
  if [ ! -f "$here/$notice" ]; then
    echo "rex-monitor: $notice not found beside install.sh." >&2
    exit 1
  fi
  install -m 644 "$here/$notice" "$dest/$notice"
done

if [ ! -f "$config_file" ]; then
  : > "$config_file"
fi

if ! grep -q '^-- >>> rex-monitor$' "$config_file"; then
  printf '\n-- >>> rex-monitor\nrequire("rex-monitor").setup()\n-- <<< rex-monitor\n' >> "$config_file"
fi

echo "Installed rex-monitor:"
echo "  binary: $dest/bin/rex-monitor"
echo "  lua:    $config_dir/rex-monitor.lua"
echo "  notices: $dest/LICENSE, $dest/NOTICE.md, $dest/THIRD_PARTY_NOTICES.md"
echo "  config: $config_file"
echo "Next: rex config check && rex config reload"
