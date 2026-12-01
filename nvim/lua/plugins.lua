------------------------------------------------------------
-- Install plugins
------------------------------------------------------------
vim.pack.add({
  -- LSP / completion
  "https://github.com/neovim/nvim-lspconfig",
  "https://github.com/mason-org/mason.nvim",
  "https://github.com/b0o/SchemaStore.nvim",
  { src = "https://github.com/Saghen/blink.cmp", version = vim.version.range("1.0") },

  -- treesitter
  { src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },
  "https://github.com/nvim-treesitter/nvim-treesitter-context",

  -- file explorer
  "https://github.com/nvim-neo-tree/neo-tree.nvim",
  "https://github.com/nvim-lua/plenary.nvim",
  "https://github.com/MunifTanjim/nui.nvim",

  -- fuzzy finder
  "https://github.com/ibhagwan/fzf-lua",

  -- git
  "https://github.com/lewis6991/gitsigns.nvim",
  "https://github.com/NeogitOrg/neogit",
  "https://github.com/sindrets/diffview.nvim",

  -- formatting
  "https://github.com/stevearc/conform.nvim",

  -- links
  "https://github.com/chrishrb/gx.nvim",

  -- claude
  "https://github.com/coder/claudecode.nvim",

  -- mini
  "https://github.com/nvim-mini/mini.statusline",
  "https://github.com/nvim-mini/mini.pairs",
  "https://github.com/nvim-mini/mini.hipatterns",
  "https://github.com/nvim-mini/mini.clue",
  "https://github.com/nvim-mini/mini.indentscope",
  'https://github.com/nvim-mini/mini.icons',

  -- file bookmarks
  { src = "https://github.com/ThePrimeagen/harpoon", version = "harpoon2" },

  --color scheme
  --"https://github.com/vague-theme/vague.nvim",
  "https://github.com/srcery-colors/srcery-vim",

  -- markdown
  'https://github.com/MeanderingProgrammer/render-markdown.nvim',

  -- debugging (DAP)
  "https://github.com/mfussenegger/nvim-dap",
  "https://github.com/rcarriga/nvim-dap-ui",
  "https://github.com/nvim-neotest/nvim-nio",
  "https://github.com/theHamsta/nvim-dap-virtual-text",

  -- discord rich presence
  "https://github.com/vyfor/cord.nvim",

  -- animations / smooth scrolling
  "https://github.com/rachartier/tiny-glimmer.nvim",
  "https://github.com/karb94/neoscroll.nvim",

  -- auto close / rename HTML & JSX tags
  "https://github.com/windwp/nvim-ts-autotag",
})

------------------------------------------------------------
-- Mason
------------------------------------------------------------
require("mason").setup()

------------------------------------------------------------
-- Completion
------------------------------------------------------------
require("blink.cmp").setup({
  -- <C-space>: trigger/open docs, <CR>: accept, <Tab>/<S-Tab>: next/prev,
  -- <C-n>/<C-p>: next/prev, <C-e>: hide, <C-k>: toggle signature help.
  keymap = { preset = "default" },
  appearance = { nerd_font_variant = "mono" },
  completion = {
    documentation = { auto_show = true, auto_show_delay_ms = 200 },
    menu = { border = "single" },
  },
  signature = { enabled = true, window = { border = "single" } },
  sources = { default = { "lsp", "path", "snippets", "buffer" } },
  -- Prebuilt binary downloaded automatically; no Rust toolchain needed.
  fuzzy = { implementation = "prefer_rust_with_warning" },
})

vim.lsp.config("*", {
  capabilities = require("blink.cmp").get_lsp_capabilities(),
})

------------------------------------------------------------
-- LSP
------------------------------------------------------------
-- Ruff
vim.lsp.config.ruff = {
  cmd = { "ruff", "server" },
  filetypes = { "python" },
  root_markers = { "pyproject.toml", "ruff.toml", ".git" },
}

-- basedpyright
vim.lsp.config.basedpyright = {
  cmd = { "basedpyright-langserver", "--stdio" },
  filetypes = { "python" },
  root_markers = { "pyproject.toml", ".git" },
  settings = {
    basedpyright = {
      analysis = {
        typeCheckingMode = "basic",
      },
    },
  },
}

-- JSON 
vim.lsp.config.jsonls = {
  cmd = { "vscode-json-language-server", "--stdio" },
  filetypes = { "json", "jsonc" },
  init_options = {
    provideFormatter = true,
  },
  settings = {
    json = {
      schemas = require("schemastore").json.schemas(),
      validate = { enable = true },
    },
  },
}

-- Markdown
vim.lsp.config.marksman = {
  cmd = { "marksman", "server" },
  filetypes = { "markdown" },
  root_markers = { ".git" },
}

-- JS 
vim.lsp.config.vtsls = {
  cmd = { "vtsls", "--stdio" },
  filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" },
  root_markers = { "package.json", ".git" },
}

-- C / C++
vim.lsp.config.clangd = {
  cmd = {
    "clangd",
    "--background-index",
    "--clang-tidy",
    "--completion-style=detailed",
    "--header-insertion=never",
  },
  filetypes = { "c", "cpp", "objc", "objcpp" },
  -- compile_commands.json (e.g. via `bear -- make`) or a plain compile_flags.txt
  -- both work as root markers; falls back to .git if neither exists yet.
  root_markers = { ".clangd", "compile_commands.json", "compile_flags.txt", ".git" },
}

vim.lsp.enable({ "ruff", "basedpyright", "jsonls", "marksman", "vtsls", "clangd" })

-- <leader>dd / <leader>dl / <leader>dw in keybinds.lua, or the built-in
-- ]d / [d jump keymaps).
vim.diagnostic.config({
  underline = false,
   virtual_text = {
    severity = vim.diagnostic.severity.ERROR,
    prefix = '■ ', 
    source = 'if_many', 
  },
  signs = { 
        active = true,
        text = {
          [vim.diagnostic.severity.ERROR] = "E",
          [vim.diagnostic.severity.WARN]  = "W",
          [vim.diagnostic.severity.HINT]  = "H",
          [vim.diagnostic.severity.INFO]  = "I",
        },
    },
  severity_sort = true,
})

------------------------------------------------------------
-- Treesitter
------------------------------------------------------------
require("nvim-treesitter").setup({
  ensure_installed = { "python", "json", "javascript", "markdown", "markdown_inline", "lua", "c", "cpp", "make" },
  highlight = { enable = true },
})
require("treesitter-context").setup()
require("nvim-ts-autotag").setup()

------------------------------------------------------------
-- File explorer
------------------------------------------------------------
require("neo-tree").setup({
  filesystem = {
    follow_current_file = { enabled = true },
    filtered_items = { hide_dotfiles = false, hide_gitignored = false },
  },
})
vim.keymap.set("n", "<leader>e", "<cmd>Neotree toggle<cr>", { desc = "Toggle file explorer" })

------------------------------------------------------------
-- Fuzzy finder
------------------------------------------------------------
local fzf = require("fzf-lua")
fzf.setup({})
vim.keymap.set("n", "<leader>ff", fzf.files, { desc = "Find files" })
vim.keymap.set("n", "<leader>fg", fzf.live_grep, { desc = "Live grep" })
vim.keymap.set("n", "<leader>fb", fzf.buffers, { desc = "Buffers" })
vim.keymap.set("n", "<leader>fs", fzf.lsp_document_symbols, { desc = "Document symbols" })

------------------------------------------------------------
-- Git
------------------------------------------------------------
require("gitsigns").setup({
  current_line_blame = true,
  current_line_blame_opts = {
    virt_text = true,
    virt_text_pos = "eol", 
    delay = 300,
  },
  current_line_blame_formatter = "<author>, <author_time:%Y-%m-%d> - <summary>",
})
vim.keymap.set("n", "<leader>gb", "<cmd>Gitsigns toggle_current_line_blame<cr>", { desc = "Toggle line blame" })
vim.keymap.set("n", "<leader>gB", "<cmd>Gitsigns blame<cr>", { desc = "Blame popup (full commit)" })

require("neogit").setup({})
vim.keymap.set("n", "<leader>gg", "<cmd>Neogit<cr>", { desc = "Open Neogit" })

require("diffview").setup({})
vim.keymap.set("n", "<leader>gh", "<cmd>DiffviewFileHistory %<cr>", { desc = "File history (timeline)" })
vim.keymap.set("n", "<leader>gH", "<cmd>DiffviewFileHistory<cr>", { desc = "Repo history" })
vim.keymap.set("v", "<leader>gh", ":DiffviewFileHistory<cr>", { desc = "File history for selection" })

------------------------------------------------------------
-- Formatting
------------------------------------------------------------
require("conform").setup({
  formatters_by_ft = {
    python = { "ruff_format" },
    javascript = { "prettier" },
    javascriptreact = { "prettier" },
    typescript = { "prettier" },
    typescriptreact = { "prettier" },
    markdown = { "prettier" },
    c = { "clang_format" },
    cpp = { "clang_format" },
  },
  formatters = {
    -- only used when the project has no .clang-format; matches the course's 4-space style
    clang_format = {
      prepend_args = function(_, ctx)
        local cfg = vim.fs.find({ ".clang-format", "_clang-format" }, { upward = true, path = ctx.dirname })
        if #cfg > 0 then return {} end
        return { "--style={BasedOnStyle: LLVM, IndentWidth: 4}" }
      end,
    },
  },
  format_on_save = { timeout_ms = 500, lsp_format = "fallback" },
})

------------------------------------------------------------
-- Command line popup
------------------------------------------------------------
require("cmdline_popup") -- lua/cmdline_popup.lua

------------------------------------------------------------
-- Link opening
------------------------------------------------------------
require("gx").setup({})

------------------------------------------------------------
-- Claude Code
------------------------------------------------------------
require("claudecode").setup()
vim.keymap.set("n", "<leader>cc", "<cmd>ClaudeCode<cr>", { desc = "Toggle Claude Code" })
vim.keymap.set("v", "<leader>cs", "<cmd>ClaudeCodeSend<cr>", { desc = "Send selection to Claude" })

------------------------------------------------------------
-- mini 
------------------------------------------------------------
local function diag_counts()
  if not vim.diagnostic.is_enabled({ bufnr = 0 }) then return "" end
  local counts = vim.diagnostic.count(0)
  local n_err = counts[vim.diagnostic.severity.ERROR] or 0
  local n_warn = counts[vim.diagnostic.severity.WARN] or 0
  local back = "%#MiniStatuslineDevinfo#"
  return string.format("%%#DiagnosticError#E%d%s %%#DiagnosticWarn#W%d%s", n_err, back, n_warn, back)
end

require("mini.statusline").setup({
  content = {
    active = function()
      local MiniStatusline = require("mini.statusline")
      local mode, mode_hl = MiniStatusline.section_mode({ trunc_width = 120 })
      local git           = MiniStatusline.section_git({ trunc_width = 40 })
      local diff          = MiniStatusline.section_diff({ trunc_width = 75 })
      local diagnostics   = diag_counts()
      local lsp           = MiniStatusline.section_lsp({ trunc_width = 75 })
      local filename      = MiniStatusline.section_filename({ trunc_width = 140 })
      local fileinfo      = MiniStatusline.section_fileinfo({ trunc_width = 120 })
      local location      = MiniStatusline.section_location({ trunc_width = 75 })
      local search        = MiniStatusline.section_searchcount({ trunc_width = 75 })

      return MiniStatusline.combine_groups({
        { hl = mode_hl,                  strings = { mode } },
        { hl = "MiniStatuslineDevinfo",  strings = { git, diff, diagnostics, lsp } },
        "%<", 
        { hl = "MiniStatuslineFilename", strings = { filename } },
        "%=", 
        { hl = "MiniStatuslineFileinfo", strings = { fileinfo } },
        { hl = mode_hl,                  strings = { search, location } },
      })
    end,
  },
})
require('mini.pairs').setup()
local hipatterns = require('mini.hipatterns')
hipatterns.setup({
  highlighters = {
    -- standalone FIXME, HACK, TODO, NOTE
    fixme = { pattern = '%f[%w]()FIXME()%f[%W]', group = 'MiniHipatternsFixme' },
    hack  = { pattern = '%f[%w]()HACK()%f[%W]',  group = 'MiniHipatternsHack'  },
    todo  = { pattern = '%f[%w]()TODO()%f[%W]',  group = 'MiniHipatternsTodo'  },
    note  = { pattern = '%f[%w]()NOTE()%f[%W]',  group = 'MiniHipatternsNote'  },
    -- #rrggbb strings shown in their own color
    hex_color = hipatterns.gen_highlighter.hex_color(),
  },
})

local miniclue = require('mini.clue')
miniclue.setup({
  triggers = {
    { mode = { 'n', 'x' }, keys = '<Leader>' },
    { mode = 'n', keys = '[' },
    { mode = 'n', keys = ']' },
    { mode = 'i', keys = '<C-x>' },           -- built-in completion
    { mode = { 'n', 'x' }, keys = 'g' },
    { mode = { 'n', 'x' }, keys = "'" },      -- marks
    { mode = { 'n', 'x' }, keys = '`' },
    { mode = { 'n', 'x' }, keys = '"' },      -- registers
    { mode = { 'i', 'c' }, keys = '<C-r>' },
    { mode = 'n', keys = '<C-w>' },           -- windows
    { mode = { 'n', 'x' }, keys = 'z' },
  },
  clues = {
   -- <Leader> group names
    { mode = { 'n', 'x' }, keys = '<Leader>c', desc = '+Claude / code' },
    { mode = 'n',          keys = '<Leader>d', desc = '+Diagnostics / debug' },
    { mode = 'n',          keys = '<Leader>f', desc = '+Find' },
    { mode = { 'n', 'x' }, keys = '<Leader>g', desc = '+Git' },
    { mode = 'n',          keys = '<Leader>s', desc = '+Split' },

    miniclue.gen_clues.square_brackets(),
    miniclue.gen_clues.builtin_completion(),
    miniclue.gen_clues.g(),
    miniclue.gen_clues.marks(),
    miniclue.gen_clues.registers(),
    miniclue.gen_clues.windows(),
    miniclue.gen_clues.z(),
  },
  window = { delay = 300 },
})
require('mini.indentscope').gen_animation.none()
require('mini.indentscope').setup({
 draw = { animation = function() return 0 end }})
require('mini.indentscope').gen_animation.none()
------------------------------------------------------------
-- Harpoon
---------------------------------------------------------------
local harpoon = require("harpoon")
harpoon:setup()

vim.keymap.set("n", "<M-m>", function() harpoon:list():add() end, { desc = "Harpoon: mark file" })
vim.keymap.set("n", "<M-e>", function() harpoon.ui:toggle_quick_menu(harpoon:list()) end, { desc = "Harpoon: quick menu" })

vim.keymap.set("n", "<M-1>", function() harpoon:list():select(1) end, { desc = "Harpoon: file 1" })
vim.keymap.set("n", "<M-2>", function() harpoon:list():select(2) end, { desc = "Harpoon: file 2" })
vim.keymap.set("n", "<M-3>", function() harpoon:list():select(3) end, { desc = "Harpoon: file 3" })
vim.keymap.set("n", "<M-4>", function() harpoon:list():select(4) end, { desc = "Harpoon: file 4" })

vim.keymap.set("n", "<M-[>", function() harpoon:list():prev() end, { desc = "Harpoon: prev" })
vim.keymap.set("n", "<M-]>", function() harpoon:list():next() end, { desc = "Harpoon: next" })

------------------------------------------------------------
-- DAP (debugging) — cppdbg (vscode-cpptools, :MasonInstall cpptools) driving GDB,
------------------------------------------------------------
local dap = require("dap")

dap.adapters.cppdbg = {
  id = "cppdbg",
  type = "executable",
  command = vim.fn.stdpath("data") .. "/mason/bin/OpenDebugAD7",
}

local gdb_common = {
  type = "cppdbg",
  MIMode = "gdb",
  miDebuggerPath = vim.fn.exepath("gdb"),
  setupCommands = {
    { description = "Enable pretty-printing for gdb", text = "-enable-pretty-printing", ignoreFailures = true },
  },
}

dap.configurations.c = {
  vim.tbl_extend("force", gdb_common, {
    name = "(gdb) Launch main.exe",
    request = "launch",
    program = "${workspaceFolder}/main.exe",
    args = {},
    stopAtEntry = false,
    cwd = "${fileDirname}",
    externalConsole = false,
  }),
  vim.tbl_extend("force", gdb_common, {
    name = "(gdb) Launch other executable",
    request = "launch",
    program = function()
      return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
    end,
    stopAtEntry = false,
    cwd = "${workspaceFolder}",
    externalConsole = false,
  }),
  vim.tbl_extend("force", gdb_common, {
    name = "(gdb) Attach to process",
    request = "attach",
    processId = require("dap.utils").pick_process,
    program = function()
      return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
    end,
  }),
}
dap.configurations.cpp = dap.configurations.c

require("dapui").setup()
require("nvim-dap-virtual-text").setup()

-- auto open/close the UI around a debug session
dap.listeners.after.event_initialized["dapui_config"] = function() require("dapui").open() end
dap.listeners.before.event_terminated["dapui_config"] = function() require("dapui").close() end
dap.listeners.before.event_exited["dapui_config"] = function() require("dapui").close() end

vim.fn.sign_define("DapBreakpoint", { text = "●", texthl = "DiagnosticError", linehl = "", numhl = "" })
vim.fn.sign_define("DapStopped", { text = "▶", texthl = "DiagnosticWarn", linehl = "DapStoppedLine", numhl = "" })

------------------------------------------------------------
-- Discord Rich Presence
------------------------------------------------------------
require("cord").setup()

------------------------------------------------------------
-- Animations / smooth scrolling
------------------------------------------------------------
-- defaults: animates yank and paste
require("tiny-glimmer").setup()
-- defaults: <C-u> <C-d> <C-b> <C-f> <C-y> <C-e> zt zz zb
require("neoscroll").setup()
