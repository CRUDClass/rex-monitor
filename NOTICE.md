# Attribution and upstream notice

`rex-monitor` is a standalone packaging of the monitor component of
[rex-stack](https://github.com/tornikegomareli/rex-stack), used under the MIT License.

- Upstream repository: https://github.com/tornikegomareli/rex-stack
- Upstream commit: `b3d7dd666ee68279a9f010643e491dcaa573b728`
- Upstream copyright: Copyright (c) 2026 Tornike Gomareli
- Upstream license: MIT (retained in `LICENSE`)

## Derived files

- `internal/monitor/*.go` — copied from upstream `internal/monitor`, except `holdwidth.go`, which adapts the pane-width logic from upstream `internal/tree/editor.go`; import paths were changed to this repository and platform/helper adjustments were made.
- `internal/rex/*.go` — copied from upstream `internal/rex`.
- `lua/rex-monitor.lua` — combined from upstream `rex/lua/rexstack/monitor.lua` and `rex/lua/rexstack/util.lua`, packaged as one Rex configuration module.
- `cmd/rex-monitor/main.go` — extracted the monitor, pause, and resume entry points from upstream `cmd/rexstack/main.go`.

Third-party dependency licenses are listed in `THIRD_PARTY_NOTICES.md`.
