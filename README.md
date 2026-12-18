# Neovim config

A small, single-file Neovim config built on Neovim's own features: the built-in plugin manager (`vim.pack`), the built-in LSP client, and the default LSP keymaps. Everything lives in `init.lua`.

## Requirements

- Neovim 0.13
- `git`, `curl`, `tar` and a C compiler (for tree-sitter parsers)
- [tree-sitter CLI](https://github.com/tree-sitter/tree-sitter) 0.26.1 or later: `cargo install tree-sitter-cli --locked`
- `ripgrep` and `fd` for Telescope: `brew install ripgrep fd`
- A [Nerd Font](https://www.nerdfonts.com) in the terminal, for file-tree icons

Plugins install themselves on first start.

## Layout

| File                  | Purpose                                                 |
| --------------------- | ------------------------------------------------------- |
| `init.lua`            | The whole config                                        |
| `nvim-pack-lock.json` | Exact plugin commits, written by `vim.pack`. Commit it. |
| `.stylua.toml`        | Lua formatting style for this repo                      |
| `CLAUDE.md`           | Notes for AI coding agents                              |
| `LICENSE`             | MIT                                                     |

## Plugins

| Plugin                            | Why                                                                            |
| --------------------------------- | ------------------------------------------------------------------------------ |
| nvim-lspconfig                    | Default settings for each language server (the client itself is built in)      |
| mason.nvim + mason-lspconfig.nvim | Install language servers and formatters; installed servers start automatically |
| blink.cmp                         | Completion menu and signature help                                             |
| nvim-treesitter (`main`)          | Installs tree-sitter parsers for highlighting, indent and folding              |
| telescope.nvim + plenary.nvim     | Fuzzy finder                                                                   |
| gitsigns.nvim                     | Git change markers in the gutter                                               |
| indent-blankline.nvim             | Indent guides                                                                  |
| conform.nvim                      | Formatting                                                                     |
| guess-indent.nvim                 | Detects each file's indentation style                                          |
| nvim-tree.lua + nvim-web-devicons | File tree (replaces netrw); icons need a Nerd Font                             |
| flexoki-neovim                    | Colorscheme (`flexoki-light`), matching the WezTerm theme                      |
| lualine.nvim                      | Statusline; colours follow the active colorscheme                              |
| nvim-autopairs                    | Auto-close brackets and quotes (skips strings/comments via tree-sitter)        |
| nvim-surround                     | Add / change / delete surrounding pairs                                        |
| todo-comments.nvim                | Highlight TODO / FIXME / NOTE comments; `:TodoTelescope` lists them            |

## Keymaps

Leader is space.

| Keys                                  | Action                                                                       |
| ------------------------------------- | ---------------------------------------------------------------------------- |
| `<space>ff` / `fg` / `fb` / `fh`      | Telescope: files / live grep / buffers / help                                |
| `<space>fm`                           | Format file (or selection) with conform                                      |
| `<space>e`                            | Toggle file tree, revealing the current file (`g?` inside it lists its keys) |
| `gd`                                  | Go to definition (LSP buffers only)                                          |
| `<Esc>`                               | Clear search highlight                                                       |
| `K` / `J` (visual)                    | Move selected lines up / down and reindent                                   |
| `<C-h>` / `<C-j>` / `<C-k>` / `<C-l>` | Move to the window left / below / above / right                              |
| `ys{motion}{char}` / `S` (visual)     | Surround text, e.g. `ysiw"` quotes a word                                    |
| `cs{old}{new}` / `ds{char}`           | Change / delete surrounding pair, e.g. `cs"'`, `ds(`                         |

Neovim's built-in LSP keymaps also work: `K` hover, `grn` rename, `gra` code action, `grr` references, `gri` implementation, `gO` symbols, `<C-]>` definition, `<C-t>` jump back, `[d` / `]d` diagnostics, `<C-s>` signature help (insert mode). Folding uses the standard `zc` / `zo` / `zM` / `zR`.

## Common tasks

| Task                        | How                                                                                                                                                                                          |
| --------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Add a language server       | `:MasonInstall <name>` (e.g. `lua-language-server`). It starts automatically. For custom settings, add a `vim.lsp.config('<name>', {...})` call before `require('mason-lspconfig').setup()`. |
| Add a parser                | `:TSInstall <lang>`                                                                                                                                                                          |
| Add a formatter             | `:MasonInstall <formatter>`, then add the filetype to `formatters_by_ft` in the conform setup. Unlisted filetypes fall back to the LSP formatter.                                            |
| Add a plugin                | Append its URL to `vim.pack.add` and its `setup()` call below. Restart Neovim.                                                                                                               |
| Remove a plugin             | Delete it from `vim.pack.add` and its setup code, restart, then `:lua vim.pack.del({ '<name>' })`.                                                                                           |
| Update plugins              | `:lua vim.pack.update()`, review, then `:write` to apply. Commit the updated `nvim-pack-lock.json`.                                                                                          |
| Update servers / formatters | `:Mason`, then `U`                                                                                                                                                                           |
| Update parsers              | `:TSUpdate`                                                                                                                                                                                  |
| Check health                | `:checkhealth` (or e.g. `:checkhealth nvim-treesitter`)                                                                                                                                      |

## Style

Format Lua with `stylua init.lua` (or `<space>fm` inside Neovim). Keep comments to one line explaining _why_ a setting exists, and prefer a built-in Neovim feature over adding a plugin.
