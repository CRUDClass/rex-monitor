# Attribution and upstream notice

`rex-monitor` is a standalone packaging of the monitor component of
[rex-stack](https://github.com/tornikegomareli/rex-stack), used under the MIT License.

- Upstream repository: https://github.com/tornikegomareli/rex-stack
- Upstream commit: `b3d7dd666ee68279a9f010643e491dcaa573b728`
- Upstream copyright: Copyright (c) 2026 Tornike Gomareli
- Upstream license: MIT (retained in `LICENSE`)

## Derived files

- `internal/monitor/*.go` — copied from upstream `internal/monitor`; `holdwidth.go` is not an upstream file and adapts the pane-width logic from upstream `internal/tree/editor.go`.
- `internal/rex/*.go` — copied from upstream `internal/rex`.
- `lua/rex-monitor.lua` — combined from upstream `rex/lua/rexstack/monitor.lua` and `rex/lua/rexstack/util.lua`, packaged as one Rex configuration module.
- `cmd/rex-monitor/main.go` — extracted the monitor, pause, and resume entry points from upstream `cmd/rexstack/main.go`.

## Modifications

- Changed Go import paths to `github.com/CRUDClass/rex-monitor`.
- Inlined the monitor's pane-width helper from upstream `internal/tree` into `internal/monitor/holdwidth.go`.
- Fixed wide-glyph rendering and terminal redraw stalls in `internal/monitor/{width,canvas,term,fixes_test}.go` (commit `1325759` in this repository).
- Merged the upstream Lua modules into a single configuration module and adapted them for standalone installation as `rex-monitor.lua`.
- Extracted the monitor, pause, and resume entry points into the standalone helper binary.

Third-party dependency licenses are listed in `THIRD_PARTY_NOTICES.md`.
