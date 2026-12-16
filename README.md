# rex-monitor

[English](README.md) | [简体中文](README.zh-CN.md)

A standalone Rex plugin for monitoring agent resource usage: it contains only the monitor component from [rex-stack](https://github.com/tornikegomareli/rex-stack).

It aggregates the processes started by each agent across all Rex sessions (including MCP servers, build processes, dev servers, and more) and shows CPU, memory, power, network, disk, and listening ports in real time. It supports filtering, sorting by metric, and ending processes.

## Features

- View agents and their descendant processes across all Rex sessions
- CPU, memory, power (watts), network, and disk statistics and trends
- Show the ports agents listen on
- Expand/collapse an agent's process list
- Sort by CPU, memory, power, network, or disk; filter by name, folder, or PID
- Confirm before ending processes; `x` sends SIGTERM, and after 3 seconds the UI hints that `X` can send SIGKILL if a process is still alive
- No dependency on rexd; loaded through Rex's official Lua configuration mechanism (`init.lua` + `require`)

## Requirements

- macOS (uses the system's `libproc`/`mach`; Xcode Command Line Tools are needed only when building from source)
- Rex 1.0.1 or newer (verified on Rex 1.0.1 / API revision 31)
- Prebuilt packages are available for `darwin/arm64` (Apple Silicon) and `darwin/amd64` (Intel)
- Building from source requires Go 1.26+ and Xcode Command Line Tools

## Installation

### Option 1: Use a prebuilt package (recommended)

Download the archive for your architecture from [GitHub Releases](https://github.com/CRUDClass/rex-monitor/releases), for example:

```sh
tar -xzf rex-monitor_0.1.1_darwin_arm64.tar.gz
cd rex-monitor_0.1.1_darwin_arm64
./install.sh
```

`install.sh` does the following:

1. Installs the binary to `~/.local/share/rex-monitor/bin/rex-monitor`
2. Installs the Lua module to `~/.config/rex/rex-monitor.lua` (if `XDG_CONFIG_HOME` or `REX_CONFIG` is set, it uses that configuration directory)
3. Installs `LICENSE`, `NOTICE.md`, and `THIRD_PARTY_NOTICES.md` to `~/.local/share/rex-monitor/`
4. Appends a re-runnable configuration block to Rex's startup config `init.lua` (default `~/.config/rex/init.lua`) without overwriting existing content:

```lua
-- >>> rex-monitor
require("rex-monitor").setup()
-- <<< rex-monitor
```

Then run:

```sh
rex config check
rex config reload
```

### Option 2: Build from source

```sh
git clone https://github.com/CRUDClass/rex-monitor.git
cd rex-monitor
make build
./install.sh
rex config check
rex config reload
```

Alternatively, copy `bin/rex-monitor` manually to `~/.local/share/rex-monitor/bin/rex-monitor`, copy `lua/rex-monitor.lua` to `~/.config/rex/rex-monitor.lua`, and load it from `~/.config/rex/init.lua`.

### Option 3: Let an agent install it (copyable prompt)

Copy the entire prompt below to an agent that can run terminal commands. It checks the environment and prefers a source build; if dependencies are missing or additional permissions are needed, it asks for your approval first.

```text
Install the Rex plugin rex-monitor (https://github.com/CRUDClass/rex-monitor.git) on my macOS machine.

Requirements:
1. First check that the machine is macOS and Rex is version 1.0.1 or newer, then read the repository's README files (README.md and README.zh-CN.md), install.sh, and uninstall.sh to confirm the installation paths and how configuration is changed.
2. Prefer a source build to get the latest fixes: verify that git, Go 1.26+, and Xcode Command Line Tools are installed. If anything is missing, tell me what needs to be installed and get my approval before installing anything; do not use sudo on your own. If I decline, explain the prebuilt package alternative instead.
3. Shallow-clone the repository into a temporary directory, then run make build, ./install.sh, rex config check, and rex config reload in order.
4. Verify that the binary, the Lua module, and the rex-monitor config block in init.lua are correctly installed, following the repository install script's handling of XDG_CONFIG_HOME and REX_CONFIG.
5. Preserve all existing configuration in init.lua, do not use rexd, do not end other processes or panes, and do not modify other plugins.
6. Stop and explain why if a command fails, Rex needs an upgrade, or system permissions are needed.

When finished, report: installation method, repository commit, verification results, and uninstall instructions.
```

## Configuration

In `~/.config/rex/init.lua`:

```lua
require("rex-monitor").setup{
  -- key = "ctrl+p>m",          -- custom shortcut
  -- leader = "ctrl+p",         -- used when key is unset: leader followed by m
  width = 72,                     -- target width of the right pane (columns)
  -- bin = "/path/to/rex-monitor", -- custom binary path
}
```

| Option | Default | Description |
| --- | --- | --- |
| `key` | `ctrl+alt+shift+m` | Shortcut to open, focus, or close the monitor pane |
| `leader` | none | Used when `key` is unset; opens the monitor with `<leader>m` (for example, `leader = "ctrl+p"` means `ctrl+p>m`) |
| `width` | `72` | Target width of the monitor pane in columns; capped at half the available width when window space is limited |
| `bin` | `$REX_MONITOR_BIN` or `~/.local/share/rex-monitor/bin/rex-monitor` | Binary path |

By default, the shortcut opens the monitor pane on the right side of the current Rex window. Pressing it again focuses the monitor if another pane has focus, or closes it if the monitor pane already has focus.

### Keys in the monitor pane

| Key | Action |
| --- | --- |
| `j` `k` / `↑` `↓`, `g` / `G` | Move selection; jump to the first / last row |
| `ctrl+u` / `ctrl+d`, `PgUp` / `PgDn` | Page up / page down |
| `enter` / `space`, `l` / `h` | Toggle the selected agent's expansion state; `l` expands and `h` collapses |
| `tab` / `shift+tab`, `1`, `2` | Switch between the agents list and the all-processes list |
| `x` | After confirmation, send SIGTERM to the selected process and its descendants; on an agent row, stop all processes it started and keep the agent running |
| `X` | After confirmation, send SIGKILL to the selected process and its descendants; a process that has already been sent SIGTERM can be force-ended directly |
| `/` | Filter the current list case-insensitively: agents by app, folder, or session; processes by name, folder, app, or PID; `esc` clears the filter |
| `s` or click a total in the header | Cycle the sort metric for the current list: CPU, memory, power, network, disk |
| `?` | Show key help |
| `q` | Close the monitor pane |

## Uninstall

```sh
./uninstall.sh
rex config check
rex config reload
```

The uninstall script removes the binary, the Lua module, and the config block added by this plugin to `init.lua`. It leaves other configuration, such as frex, untouched.

## License and provenance

- This project is licensed under the MIT License; see [LICENSE](LICENSE).
- Derived from the monitor component of [rex-stack](https://github.com/tornikegomareli/rex-stack) (MIT, Copyright (c) 2026 Tornike Gomareli). Upstream copyright notices are retained and modifications are documented in [NOTICE.md](NOTICE.md).
- Third-party dependency licenses are listed in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
- Not an official Rex/Superlogical plugin.
