-- SPDX-License-Identifier: MIT
-- rex-monitor: a live agent resource monitor for Rex.
--
-- Load this file with Rex's configuration file, beside init.lua:
--
--   require("rex-monitor").setup()
--
-- Adapted from rex-stack's monitor (MIT, Copyright (c) 2026 Tornike Gomareli).
local M = {}

local TERMINAL = "com.superlogical.terminal"
local SHELL = "com.superlogical.terminal.shell"
local DEFAULT_WIDTH = 72

local function run(argv)
  local r, err = rex.exec(argv)
  if not r then
    error("rex-monitor: " .. tostring(err))
  end
  if not r.ok then
    error("rex-monitor: " .. (r.stderr ~= "" and r.stderr or "failed"))
  end
  return r.stdout
end

-- The part of the window's width that cols columns take, measured from block.
local function width_share(layout, block, cols)
  local function find(n)
    if n.block_id == block then
      return n
    end
    if n.split then
      return find(n.split.before) or find(n.split.after)
    end
  end
  local node = find(layout)
  local size = rex.block.call(TERMINAL, "size", { block_id = block })
  -- Without an owner, no window shows the pane and its size is not real.
  if not (node and size and size.owner and size.columns > 0 and node.rect[3] > 0) then
    return 0.5
  end
  return math.min(0.5, cols / (size.columns / node.rect[3]))
end

-- A pane cols wide across the whole height of the window, on one side,
-- labeled label. The key focuses the pane, and closes it when it has the focus.
local function side_pane(bin, ctx, label, side, cols, command)
  local view = rex.session.view{ session_id = ctx.session_id }
  for _, w in ipairs(view and view.windows or {}) do
    local tiled, here, pane
    for _, layer in ipairs(w.layers) do
      if layer.kind == "tiled" then
        tiled = layer
      end
      for _, b in ipairs(layer.blocks) do
        if b.block_id == ctx.block_id then
          here = true
        end
        if b.label == label and layer.kind == "tiled" then
          pane = b.block_id
        end
      end
    end
    if here and tiled then
      if pane == ctx.block_id then
        return rex.call("block.close", { session_id = ctx.session_id, block_id = pane })
      elseif pane then
        return rex.session.focus_block{ session_id = ctx.session_id, block_id = pane }
      end
      -- The pane opens at its width, and the app neither evens out its panes
      -- nor animates it for the next second.
      local share = width_share(tiled.layout, ctx.block_id, cols)
      run{ bin, "pause" }
      local root = tiled.layout
      return rex.session.new_split{
        anchor_id = root.block_id or root.split.split_id,
        direction = "horizontal",
        side = side,
        ratio = side == "before" and share or 1 - share,
        focus = true,
        layout = rex.layout.block{ flavor = SHELL, label = label, options = { command = command, shell = "none" } },
      }
    end
  end
end

--- Install the monitor action and its key binding.
--- @param opts table|nil
---   bin: path to the rex-monitor binary (default: $REX_MONITOR_BIN or ~/.local/share/rex-monitor/bin/rex-monitor)
---   key: key chord that toggles the monitor
---   leader: leader key; when set, the monitor is <leader> m
---   width: pane width in columns (default 72)
function M.setup(opts)
  opts = opts or {}
  local home = os.getenv("HOME") or "."
  local bin = opts.bin or os.getenv("REX_MONITOR_BIN") or (home .. "/.local/share/rex-monitor/bin/rex-monitor")
  local width = opts.width or DEFAULT_WIDTH
  local action = "rex_monitor_toggle"
  rex.action{
    name = action,
    title = "Monitor: Toggle Agent Resources",
    description = "Show the CPU, memory, power, network, disk and ports of each agent and the processes it starts, and end them.",
    category = "rex-monitor",
    keywords = "monitor resources cpu memory ram power energy watts disk network ports processes kill agent usage top btop",
    run = function(ctx)
      return side_pane(bin, ctx, "monitor", "after", width, { bin, "monitor", "--pane", ctx.block_id })
    end,
  }
  local key = opts.key or (opts.leader and (opts.leader .. ">m")) or "ctrl+alt+shift+m"
  rex.bind(key, action)
end

return M
