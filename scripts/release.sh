#!/bin/sh
set -eu

here=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$here"
version="${VERSION:-0.1.0}"
dist="$here/dist"
rm -rf "$dist"
mkdir -p "$dist"

build_arch() {
  arch="$1"
  dir="$dist/rex-monitor_${version}_darwin_${arch}"
  mkdir -p "$dir"
  CGO_ENABLED=1 GOOS=darwin GOARCH="$arch" go build -trimpath -ldflags "-s -w" -o "$dir/rex-monitor" ./cmd/rex-monitor
  cp lua/rex-monitor.lua "$dir/rex-monitor.lua"
  cp install.sh uninstall.sh LICENSE NOTICE.md THIRD_PARTY_NOTICES.md README.md README.zh-CN.md "$dir/"
  chmod +x "$dir/install.sh" "$dir/uninstall.sh" "$dir/rex-monitor"
  tar -C "$dist" -czf "$dist/rex-monitor_${version}_darwin_${arch}.tar.gz" "rex-monitor_${version}_darwin_${arch}"
}

build_arch arm64
build_arch amd64

(cd "$dist" && shasum -a 256 *.tar.gz > SHA256SUMS)
ls -lh "$dist"
