# rex-monitor

Rex 的 Agent 资源监视器，独立插件版：只包含 [rex-stack](https://github.com/tornikegomareli/rex-stack) 的 monitor 组件。

它把所有 Rex 会话中每个 Agent 启动的进程（包括 MCP server、构建进程、dev server 等）聚合起来，实时显示 CPU、内存、功耗、网络、磁盘和监听端口，并支持筛选、按指标排序和结束进程。

## 功能

- 跨所有 Rex 会话查看 Agent 和其子进程
- CPU、内存、功耗（瓦特）、网络、磁盘统计与趋势
- 显示 Agent 监听的端口
- 展开/收起 Agent 的进程列表
- 按 CPU、内存、功耗、网络、磁盘排序，按名称/目录/pid 过滤
- 结束进程前确认（SIGTERM，3 秒后可强制 SIGKILL）
- 不依赖 rexd，使用 Rex 官方 Lua 配置机制 `init.lua` + `require` 加载

## 系统要求

- macOS（使用 `libproc`/`mach`，需要 Xcode Command Line Tools）
- Rex 1.0 或更新版本
- 预编译包提供 `darwin/arm64`（Apple Silicon）和 `darwin/amd64`（Intel）
- 从源码构建需要 Go 1.26+ 和 Xcode Command Line Tools

## 安装

### 方式一：使用预编译包（推荐）

从 [GitHub Releases](https://github.com/CRUDClass/rex-monitor/releases) 下载对应架构的压缩包，例如：

```sh
tar -xzf rex-monitor_0.1.0_darwin_arm64.tar.gz
cd rex-monitor_0.1.0_darwin_arm64
./install.sh
```

`install.sh` 会：

1. 把二进制安装到 `~/.local/share/rex-monitor/bin/rex-monitor`
2. 把 Lua 模块安装到 `~/.config/rex/rex-monitor.lua`（若设置了 `XDG_CONFIG_HOME` 或 `REX_CONFIG`，则放在配置目录中）
3. 在 `~/.config/rex/init.lua` 末尾加入一段可重复执行的配置块（不会覆盖已有内容）：

```lua
-- >>> rex-monitor
require("rex-monitor").setup()
-- <<< rex-monitor
```

之后执行：

```sh
rex config check
rex config reload
```

### 方式二：从源码安装

```sh
git clone https://github.com/CRUDClass/rex-monitor.git
cd rex-monitor
make build
./install.sh
rex config check
rex config reload
```

也可以手动把 `bin/rex-monitor` 放到 `~/.local/share/rex-monitor/bin/rex-monitor`，把 `lua/rex-monitor.lua` 复制到 `~/.config/rex/rex-monitor.lua`，并在 `~/.config/rex/init.lua` 中加载。

## 配置

在 `~/.config/rex/init.lua` 中：

```lua
require("rex-monitor").setup{
  -- key = "ctrl+p>m",          -- 自定义按键
  -- leader = "ctrl+p",         -- 使用 leader，对应 leader 然后 m
  width = 72,                     -- 右侧面板宽度（列）
  -- bin = "/path/to/rex-monitor", -- 自定义二进制路径
}
```

| 选项 | 默认值 | 说明 |
| --- | --- | --- |
| `key` | `ctrl+alt+shift+m` | 打开/聚焦/关闭 monitor 面板的快捷键 |
| `leader` | 无 | 设置后使用 `<leader>m`（例如 `leader = "ctrl+p"` 对应 `ctrl+p>m`） |
| `width` | `72` | monitor 面板宽度（列） |
| `bin` | `$REX_MONITOR_BIN` 或 `~/.local/share/rex-monitor/bin/rex-monitor` | 二进制路径 |

### monitor 面板内按键

| 按键 | 作用 |
| --- | --- |
| `enter` `l` `h` | 显示/隐藏所选 Agent 的进程 |
| `tab` `1` `2` | 切换 Agent 列表 / 所有进程列表 |
| `x` | 结束所选进程（在 Agent 上则停止其启动的全部进程，保留 Agent） |
| `X` | 强制 SIGKILL |
| `/` | 按名称、目录或 pid 过滤 |
| `s` 或点击总计 | 按 CPU、内存、功耗、网络、磁盘排序 |

## 卸载

```sh
./uninstall.sh
rex config check
rex config reload
```

卸载脚本会移除二进制、Lua 模块以及 `init.lua` 中由本插件添加的配置块；不会改动 frex 等其他配置。

## 许可与来源

- 本项目采用 MIT License，见 [LICENSE](LICENSE)。
- 来源于 [rex-stack](https://github.com/tornikegomareli/rex-stack) 的 monitor 组件（MIT，Copyright (c) 2026 Tornike Gomareli），保留上游版权声明并在此基础上修改，详见 [NOTICE.md](NOTICE.md)。
- 第三方依赖许可证见 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。
- 非 Rex/Superlogical 官方插件。
