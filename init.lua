-- Must be set before any <leader> mapping is defined.
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- nvim-tree replaces netrw; disable netrw this early so it never loads.
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

vim.o.number = true
vim.o.relativenumber = true

-- Indent with 4 spaces; .editorconfig files and filetype plugins (e.g. Go uses tabs) still override this.
vim.o.expandtab = true
vim.o.tabstop = 4
vim.o.shiftwidth = 4

-- Search: case-insensitive unless the pattern has a capital. hlsearch/incsearch are already on by default.
vim.o.ignorecase = true
vim.o.smartcase = true
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR><Esc>', { desc = 'Clear search highlight' })

-- Move selected lines (J/K, like VS Code's Alt+Up/Down): reselect (gv) and reindent (=) after each move.
vim.keymap.set('x', 'J', ":m '>+1<CR>gv=gv", { silent = true, desc = 'Move selection down' })
vim.keymap.set('x', 'K', ":m '<-2<CR>gv=gv", { silent = true, desc = 'Move selection up' })

vim.pack.add {
  -- nvim-lspconfig only supplies server defaults (lsp/*.lua); the client is built in.
  'https://github.com/neovim/nvim-lspconfig',
  'https://github.com/mason-org/mason.nvim',
  'https://github.com/mason-org/mason-lspconfig.nvim',
  -- release tag so blink downloads its prebuilt fuzzy matcher
  { src = 'https://github.com/saghen/blink.cmp', version = vim.version.range '1.*' },
  -- main is the rewrite for nvim 0.12+; master is frozen
  { src = 'https://github.com/nvim-treesitter/nvim-treesitter', version = 'main' },
  'https://github.com/nvim-lua/plenary.nvim', -- telescope dependency
  { src = 'https://github.com/nvim-telescope/telescope.nvim', version = vim.version.range '0.2.*' },
  'https://github.com/lewis6991/gitsigns.nvim',
  'https://github.com/stevearc/conform.nvim',
  'https://github.com/NMAC427/guess-indent.nvim',
  'https://github.com/lukas-reineke/indent-blankline.nvim',
  'https://github.com/nvim-tree/nvim-tree.lua',
  'https://github.com/nvim-tree/nvim-web-devicons', -- file icons; needs a Nerd Font in the terminal
  'https://github.com/kepano/flexoki-neovim', -- matches the flexoki-light WezTerm scheme
  'https://github.com/nvim-lualine/lualine.nvim',
}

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
require('blink.cmp').setup {
  signature = { enabled = true },
}

vim.diagnostic.config { virtual_text = true }

-- Built-in `gd` is a plain text search in the current file; point it at LSP when a server is attached.
-- Default alternative, no mapping needed: <C-]> jumps to the LSP definition (via tagfunc), <C-t> jumps back.
vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(ev)
    vim.keymap.set('n', 'gd', vim.lsp.buf.definition, { buffer = ev.buf, desc = 'LSP definition' })
  end,
})

-- nvim-treesitter main only installs parsers (:TSInstall <lang>); starting them is up to us.
vim.api.nvim_create_autocmd('FileType', {
  callback = function(ev)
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
    vim.opt_local.formatoptions:remove { 'r', 'o' }
  end,
})

vim.o.foldlevelstart = 99 -- open files unfolded; zc/zo/zM/zR to fold

-- Telescope loads on first use (~5ms off startup); it needs no setup() with default options.
for keys, picker in pairs { ff = 'find_files', fg = 'live_grep', fb = 'buffers', fh = 'help_tags' } do
  vim.keymap.set('n', '<leader>' .. keys, function()
    require('telescope.builtin')[picker]()
  end, { desc = 'Telescope ' .. picker })
end

require('gitsigns').setup()
-- Draws guides for both tab and space indentation, adapting to each buffer's shiftwidth.
-- Soft guides: thin bar in Flexoki's faint UI greys, re-applied whenever the colorscheme loads.
local ibl_hooks = require 'ibl.hooks'
ibl_hooks.register(ibl_hooks.type.HIGHLIGHT_SETUP, function()
  vim.api.nvim_set_hl(0, 'IblIndent', { fg = '#DAD8CE' }) -- flexoki-150
  vim.api.nvim_set_hl(0, 'IblScope', { fg = '#B7B5AC' }) -- flexoki-300
end)
require('ibl').setup { indent = { char = '▏' } }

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

require('nvim-tree').setup()
vim.keymap.set('n', '<leader>e', '<cmd>NvimTreeFindFileToggle<CR>', { desc = 'File tree (reveal current file)' })

vim.cmd.colorscheme 'flexoki-light'
-- theme 'auto' builds the statusline colours from the active colorscheme (flexoki ships no lualine theme).
require('lualine').setup()
