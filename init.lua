-- Neovim 0.13 config. Single file, built-in plugin manager (vim.pack).
-- Sections run top to bottom; order matters where a comment says so.
-- See README.md for the plugin list, keymaps and how to add/update things.

-- Cache compiled Lua modules; first so every require benefits.
vim.loader.enable()

--------------------------------------------------------------------------------
-- Early globals (must run before anything else)
--------------------------------------------------------------------------------

-- Leader must be set before any <leader> mapping is defined.
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- nvim-tree replaces netrw; disable netrw this early so it never loads.
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

--------------------------------------------------------------------------------
-- Options
--------------------------------------------------------------------------------

-- Display
vim.o.number = true
vim.o.relativenumber = true
vim.o.signcolumn = 'yes' -- always reserve the gutter so git/diagnostic signs don't shift text
vim.o.scrolloff = 8 -- keep 8 lines visible above/below the cursor

-- Windows and files
vim.o.splitright = true
vim.o.splitbelow = true
vim.o.undofile = true -- keep undo history after closing a file
vim.o.updatetime = 250 -- faster gitsigns/diagnostic refresh (default 4000ms)

-- Indentation: 4 spaces by default. guess-indent, .editorconfig and filetype
-- plugins (e.g. Go uses tabs) override this per buffer.
vim.o.expandtab = true
vim.o.tabstop = 4
vim.o.shiftwidth = 4

-- Search: case-insensitive unless the pattern has a capital.
-- hlsearch/incsearch are already on by default.
vim.o.ignorecase = true
vim.o.smartcase = true

-- Folding: open files unfolded; zc/zo/zM/zR to fold.
-- The fold method itself is set per buffer in the Tree-sitter section.
vim.o.foldlevelstart = 99

--------------------------------------------------------------------------------
-- General keymaps (plugin keymaps live next to their plugin's setup)
--------------------------------------------------------------------------------

vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR><Esc>', { desc = 'Clear search highlight' })

-- Move selected lines (J/K, like VS Code's Alt+Up/Down): reselect (gv) and reindent (=) after each move.
vim.keymap.set('x', 'J', ":m '>+1<CR>gv=gv", { silent = true, desc = 'Move selection down' })
vim.keymap.set('x', 'K', ":m '<-2<CR>gv=gv", { silent = true, desc = 'Move selection up' })

-- Move between windows with Ctrl+h/j/k/l instead of <C-w>h/j/k/l.
for _, key in ipairs { 'h', 'j', 'k', 'l' } do
  vim.keymap.set('n', '<C-' .. key .. '>', '<C-w>' .. key, { desc = 'Go to window ' .. key })
end

--------------------------------------------------------------------------------
-- Plugins
-- Installed on first start. Update with :lua vim.pack.update(); exact commits
-- are recorded in nvim-pack-lock.json (commit it with any change here).
--------------------------------------------------------------------------------

vim.pack.add {
  -- LSP and completion
  -- nvim-lspconfig only supplies server defaults (lsp/*.lua); the client is built in.
  'https://github.com/neovim/nvim-lspconfig',
  'https://github.com/mason-org/mason.nvim',
  'https://github.com/mason-org/mason-lspconfig.nvim',
  -- release tag so blink downloads its prebuilt fuzzy matcher
  { src = 'https://github.com/saghen/blink.cmp', version = vim.version.range '1.*' },

  -- Syntax
  -- main is the rewrite for nvim 0.12+; master is frozen
  { src = 'https://github.com/nvim-treesitter/nvim-treesitter', version = 'main' },

  -- Navigation
  'https://github.com/nvim-lua/plenary.nvim', -- telescope and todo-comments dependency
  { src = 'https://github.com/nvim-telescope/telescope.nvim', version = vim.version.range '0.2.*' },
  'https://github.com/nvim-tree/nvim-tree.lua',
  'https://github.com/nvim-tree/nvim-web-devicons', -- file icons; needs a Nerd Font in the terminal

  -- Editing
  'https://github.com/stevearc/conform.nvim',
  'https://github.com/NMAC427/guess-indent.nvim',
  'https://github.com/windwp/nvim-autopairs',
  { src = 'https://github.com/kylechui/nvim-surround', version = vim.version.range '4.*' },
  { src = 'https://github.com/folke/todo-comments.nvim', version = vim.version.range '1.*' },

  -- UI
  'https://github.com/lewis6991/gitsigns.nvim',
  'https://github.com/lukas-reineke/indent-blankline.nvim',
  'https://github.com/kepano/flexoki-neovim',
  'https://github.com/nvim-lualine/lualine.nvim',
}

--------------------------------------------------------------------------------
-- LSP and completion
-- Servers are installed with :Mason; mason-lspconfig enables each one.
--------------------------------------------------------------------------------

-- Per-server settings must be declared before mason-lspconfig enables the servers.
-- Teach lua_ls about Neovim's runtime so `vim` isn't an undefined global.
vim.lsp.config('lua_ls', {
  settings = {
    Lua = {
      runtime = { version = 'LuaJIT' },
      workspace = { checkThirdParty = false, library = { vim.env.VIMRUNTIME } },
    },
  },
})

require('mason').setup()
-- Servers installed with :Mason / :MasonInstall are enabled automatically.
require('mason-lspconfig').setup()

-- blink.cmp also advertises its completion capabilities to every LSP server.
-- Keys: <Tab>/<S-Tab> select (or jump snippet fields), <CR> accept, <C-e> close, <C-space> open.
require('blink.cmp').setup {
  keymap = {
    preset = 'enter',
    ['<Tab>'] = { 'select_next', 'snippet_forward', 'fallback' },
    ['<S-Tab>'] = { 'select_prev', 'snippet_backward', 'fallback' },
  },
  signature = { enabled = true },
}

vim.diagnostic.config { virtual_text = true }

-- Built-in `gd` is a plain text search in the current file; point it at LSP when a server is attached.
-- Default alternative, no mapping needed: <C-]> jumps to the LSP definition (via tagfunc), <C-t> jumps back.
-- Other LSP keys are Neovim defaults: K, grn, gra, grr, gri, gO, [d/]d.
vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(ev)
    vim.keymap.set('n', 'gd', vim.lsp.buf.definition, { buffer = ev.buf, desc = 'LSP definition' })
  end,
})

--------------------------------------------------------------------------------
-- Tree-sitter
-- nvim-treesitter main only installs parsers (:TSInstall <lang>); starting
-- highlighting, indent and folding for each buffer is up to us.
--------------------------------------------------------------------------------

vim.api.nvim_create_autocmd('FileType', {
  callback = function(ev)
    -- Fails quietly when no parser is installed; the buffer keeps regex highlighting.
    if pcall(vim.treesitter.start, ev.buf) then
      vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"

      -- FileType can fire for a buffer that isn't in the current window (e.g. a picker preview).
      local win = vim.fn.bufwinid(ev.buf)
      if win ~= -1 then
        vim.wo[win][0].foldmethod = 'expr'
        vim.wo[win][0].foldexpr = 'v:lua.vim.treesitter.foldexpr()'
      end
    end
  end,
})

-- Don't continue comments on <CR> or o/O. Filetype plugins re-add these flags, hence the FileType autocmd.
vim.api.nvim_create_autocmd('FileType', {
  callback = function()
    vim.opt_local.formatoptions:remove 'ro'
  end,
})

--------------------------------------------------------------------------------
-- Navigation
--------------------------------------------------------------------------------

-- Telescope loads on first use (~5ms off startup); it needs no setup() with default options.
for keys, picker in pairs { ff = 'find_files', fg = 'live_grep', fb = 'buffers', fh = 'help_tags' } do
  vim.keymap.set('n', '<leader>' .. keys, function()
    require('telescope.builtin')[picker]()
  end, { desc = 'Telescope ' .. picker })
end

-- File tree. Press g? inside it for its keys.
require('nvim-tree').setup {
  update_focused_file = { enable = true }, -- follow the current buffer in the tree
}
vim.keymap.set('n', '<leader>e', '<cmd>NvimTreeFindFileToggle<CR>', { desc = 'File tree (reveal current file)' })

--------------------------------------------------------------------------------
-- Editing
--------------------------------------------------------------------------------

-- Formatting. Binaries come from Mason, except gofmt/rustfmt (language toolchains).
local prettier = { 'prettier' }
require('conform').setup {
  formatters_by_ft = {
    lua = { 'stylua' },
    python = { 'black' },
    go = { 'gofmt' },
    rust = { 'rustfmt' },
    c = { 'clang-format' },
    cpp = { 'clang-format' },
    javascript = prettier,
    typescript = prettier,
    javascriptreact = prettier,
    typescriptreact = prettier,
    json = prettier,
    css = prettier,
    html = prettier,
    markdown = prettier,
    yaml = prettier,
  },
  -- Filetypes not listed above fall back to the attached LSP server's formatter.
  default_format_opts = { lsp_format = 'fallback' },
}
vim.keymap.set({ 'n', 'x' }, '<leader>fm', function()
  require('conform').format()
end, { desc = 'Format' })

-- Match each file's existing indentation; the 4-space defaults above apply to new/empty files.
require('guess-indent').setup()

-- check_ts: use tree-sitter to skip pairing inside strings/comments.
require('nvim-autopairs').setup { check_ts = true }

-- nvim-surround needs no setup: ys{motion}{char}, cs{old}{new}, ds{char}, S in visual mode.

-- Highlights TODO/FIXME/NOTE/HACK/WARN/PERF; :TodoTelescope lists them.
require('todo-comments').setup()

--------------------------------------------------------------------------------
-- UI
--------------------------------------------------------------------------------

-- Git change markers in the sign column.
require('gitsigns').setup()

-- Indent guides for both tabs and spaces, following each buffer's shiftwidth.
-- Soft guides: thin bar in Flexoki's faint UI greys. The hook re-applies the
-- colours whenever a colorscheme loads, so it must be registered before setup().
local ibl_hooks = require 'ibl.hooks'
ibl_hooks.register(ibl_hooks.type.HIGHLIGHT_SETUP, function()
  vim.api.nvim_set_hl(0, 'IblIndent', { fg = '#DAD8CE' }) -- flexoki-150
  vim.api.nvim_set_hl(0, 'IblScope', { fg = '#B7B5AC' }) -- flexoki-300
end)
require('ibl').setup { indent = { char = '▏' } }

vim.cmd.colorscheme 'flexoki-light'

-- Statusline. theme 'auto' builds its colours from the active colorscheme
-- (flexoki ships no lualine theme), so this comes after the colorscheme.
require('lualine').setup {
  sections = { lualine_c = { { 'filename', path = 1 } } }, -- path relative to the project
}
