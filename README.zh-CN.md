# rex-monitor

[English](README.md) | **简体中文**

Rex 的 Agent 资源监视器，独立插件版：只包含 [rex-stack](https://github.com/tornikegomareli/rex-stack) 的 monitor 组件。

它把所有 Rex 会话中每个 Agent 启动的进程（包括 MCP server、构建进程、dev server 等）聚合起来，实时显示 CPU、内存、功耗、网络、磁盘和监听端口，并支持筛选、按指标排序和结束进程。

## 功能

- 跨所有 Rex 会话查看 Agent 和其子进程
- CPU、内存、功耗（瓦特）、网络、磁盘统计与趋势
- 显示 Agent 监听的端口
- 展开/收起 Agent 的进程列表
- 按 CPU、内存、功耗、网络、磁盘排序，按名称/目录/pid 过滤
- 结束进程前确认；`x` 发送 SIGTERM，3 秒后仍存活会提示可用 `X` 发送 SIGKILL
- 不依赖 rexd，使用 Rex 官方 Lua 配置机制 `init.lua` + `require` 加载

## 系统要求

- macOS（使用系统自带的 `libproc`/`mach`；只有从源码构建时才需要 Xcode Command Line Tools）
- Rex 1.0.1 或更新版本（当前在 Rex 1.0.1 / API revision 31 上验证）
- 预编译包提供 `darwin/arm64`（Apple Silicon）和 `darwin/amd64`（Intel）
- 从源码构建需要 Go 1.26+ 和 Xcode Command Line Tools

## 安装

### 方式一：使用预编译包（推荐）

从 [GitHub Releases](https://github.com/CRUDClass/rex-monitor/releases) 下载对应架构的压缩包，例如：

```sh
tar -xzf rex-monitor_0.1.1_darwin_arm64.tar.gz
cd rex-monitor_0.1.1_darwin_arm64
./install.sh
```

`install.sh` 会：

1. 把二进制安装到 `~/.local/share/rex-monitor/bin/rex-monitor`
2. 把 Lua 模块安装到 `~/.config/rex/rex-monitor.lua`（若设置了 `XDG_CONFIG_HOME` 或 `REX_CONFIG`，则放在配置目录中）
3. 把 `LICENSE`、`NOTICE.md` 和 `THIRD_PARTY_NOTICES.md` 安装到 `~/.local/share/rex-monitor/`
4. 在 Rex 的启动配置 `init.lua`（默认 `~/.config/rex/init.lua`）末尾加入一段可重复执行的配置块（不会覆盖已有内容）：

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

### 方式三：让 Agent 安装（复制提示词）

把下面整段提示词复制给能执行终端命令的 Agent。它会检查环境并优先从源码构建；遇到缺少依赖或需要额外权限时会先征求你的同意。

```text
请在我的 macOS 上安装 Rex 插件 rex-monitor（https://github.com/CRUDClass/rex-monitor.git）。

要求：
1. 先检查系统是否为 macOS、Rex 版本是否为 1.0.1 或更新版本，再阅读仓库中的 README（README.md 和 README.zh-CN.md）、install.sh 和 uninstall.sh，确认安装路径与配置修改方式。
2. 优先从源码构建以获取最新修复：确认 git、Go 1.26+ 和 Xcode Command Line Tools 已安装；如缺少，先告诉我需要安装什么并征得同意，不要自行使用 sudo。如果我不同意，再说明可用的预编译包选项。
3. 将仓库浅克隆到临时目录，依次执行 make build、./install.sh、rex config check、rex config reload。
4. 验证二进制文件、Lua 模块和 init.lua 中的 rex-monitor 配置块已经正确安装，并遵循仓库安装脚本对 XDG_CONFIG_HOME 和 REX_CONFIG 的处理。
5. 保留 init.lua 中所有已有配置，不使用 rexd，不结束其他进程或面板，不修改其他插件。
6. 遇到命令失败、需要升级 Rex 或需要系统权限时停止并说明原因。

完成后报告：安装方式、仓库提交版本、验证结果和卸载方法。
```

## 配置

在 `~/.config/rex/init.lua` 中：

```lua
require("rex-monitor").setup{
  -- key = "ctrl+p>m",          -- 自定义按键
  -- leader = "ctrl+p",         -- 未设置 key 时使用：leader 然后 m
  width = 72,                     -- 右侧面板目标宽度（列）
  -- bin = "/path/to/rex-monitor", -- 自定义二进制路径
}
```

| 选项 | 默认值 | 说明 |
| --- | --- | --- |
| `key` | `ctrl+alt+shift+m` | 打开/聚焦/关闭 monitor 面板的快捷键 |
| `leader` | 无 | 未设置 `key` 时生效，使用 `<leader>m`（例如 `leader = "ctrl+p"` 对应 `ctrl+p>m`） |
| `width` | `72` | monitor 面板目标宽度（列）；窗口空间不足时最多占一半宽度 |
| `bin` | `$REX_MONITOR_BIN` 或 `~/.local/share/rex-monitor/bin/rex-monitor` | 二进制路径 |

默认快捷键会在当前 Rex 窗口右侧打开 monitor 面板；焦点在其他面板时再次按下会聚焦 monitor，焦点在 monitor 面板时再次按下会关闭它。

### monitor 面板内按键

| 按键 | 作用 |
| --- | --- |
| `j` `k` / `↑` `↓`、`g` / `G` | 移动选中项、跳到首项 / 末项 |
| `ctrl+u` / `ctrl+d`、`PgUp` / `PgDn` | 翻页 |
| `enter` / `space`、`l` / `h` | 切换所选 Agent 的展开状态；`l` 展开、`h` 收起 |
| `tab` / `shift+tab`、`1`、`2` | 在 Agent 列表与所有进程列表之间切换 |
| `x` | 确认后向所选进程及其子孙进程发送 SIGTERM；在 Agent 行上停止它启动的全部进程并保留 Agent |
| `X` | 确认后向所选进程及其子孙进程发送 SIGKILL；已发送过 SIGTERM 的进程可直接强制结束 |
| `/` | 不区分大小写地过滤当前列表：Agent 按应用、目录、会话；进程按名称、目录、应用、PID；`esc` 清空 |
| `s` 或点击表头总计 | 切换当前列表的排序指标：CPU、内存、功耗、网络、磁盘 |
| `?` | 显示按键帮助 |
| `q` | 关闭 monitor 面板 |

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
