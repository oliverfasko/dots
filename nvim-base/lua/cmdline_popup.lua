local ui = require("vim._core.ui2")
ui.enable({})

local cmdline = require("vim._core.ui2.cmdline")
local api = vim.api
local show, hide = cmdline.cmdline_show, cmdline.cmdline_hide

local saved -- window options to restore; non-nil while the popup is open

local function title_for(text)
  -- "!cmd", optionally after a range: "%!sort", "'<,'>!fmt", "1,5!sort"
  if text:match("^[%s%%%d.$,;'<>+-]*!") then return " Shell " end
  if text:match("^lua[%s=]") or text:match("^=") then return " Lua " end
  if text:match("^he?l?p?%s") then return " Help " end
  return " Command "
end

local function open_popup(text)
  local win = ui.wins.cmd
  if not saved then
    saved = { wrap = vim.wo[win].wrap, winhighlight = vim.wo[win].winhighlight }
    -- no wrapping: long commands scroll sideways, and 'cmdheight' never grows
    vim.wo[win][0].wrap = false
    vim.wo[win][0].winhighlight = "Normal:NormalFloat,FloatBorder:FloatBorder,Search:,CurSearch:,IncSearch:"
  end

  local width = math.max(20, math.min(70, vim.o.columns - 4))
  local row = math.floor(vim.o.lines * 0.3)
  local col = math.floor((vim.o.columns - width - 2) / 2)
  api.nvim_win_set_config(win, {
    relative = "editor",
    row = row,
    col = col,
    width = width,
    height = 1,
    border = "rounded",
    title = title_for(text),
    title_pos = "center",
    hide = false,
  })
  -- tells blink.cmp where to put its menu: just below the bottom border
  vim.g.ui_cmdline_pos = { row + 3, col }
end

local function close_popup()
  if not saved then return end
  local win = ui.wins.cmd
  if api.nvim_win_is_valid(win) then
    api.nvim_win_set_config(win, {
      relative = "laststatus",
      row = 1,
      col = 0,
      width = 10000,
      border = "none",
      hide = ui.cmdheight == 0,
    })
    vim.wo[win][0].wrap = saved.wrap
    vim.wo[win][0].winhighlight = saved.winhighlight
  end
  saved, vim.g.ui_cmdline_pos = nil, nil
end

cmdline.cmdline_show = function(content, pos, firstc, ...)
  show(content, pos, firstc, ...)
  -- search, input() prompts and multi-line input keep the normal position
  if firstc == ":" and not cmdline.prompt and cmdline.srow == 0 then
    local text = {}
    for _, chunk in ipairs(content) do
      text[#text + 1] = chunk[2]
    end
    open_popup(table.concat(text))
  else
    close_popup()
  end
end

cmdline.cmdline_hide = function(...)
  close_popup()
  return hide(...)
end
