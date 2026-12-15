# Neovim config

Single-file config (`init.lua`) for Neovim 0.13, using the built-in `vim.pack` plugin manager. Read `README.md` for the plugin list and keymaps.

## Conventions

- Prefer Neovim built-ins (`vim.lsp.config`/`vim.lsp.enable`, `vim.pack`, default `gr*` LSP keymaps) over plugins; add a plugin only when the built-in can't do the job, and say why in a one-line comment.
- Add plugins to the single `vim.pack.add` list. Pin a `version` when the plugin ships releases (`vim.version.range '1.*'`) or needs a branch (`nvim-treesitter` is `main`). `nvim-pack-lock.json` is the lockfile: commit it with the change.
- LSP servers come from Mason only; `mason-lspconfig` enables every installed server. Per-server settings go in a `vim.lsp.config('<name>', ...)` call placed before `require('mason-lspconfig').setup()`.
- Formatters are wired in conform's `formatters_by_ft`; their binaries come from Mason (or the language toolchain, e.g. `gofmt`, `rustfmt`).
- Lua style is set by `.stylua.toml`: 2 spaces, single quotes, no parentheses around a lone table/string argument. Run `stylua init.lua` after editing.
- `<leader>` is space and is set at the top of `init.lua`; every `<leader>` mapping must come after it.

## Gotchas

- `init.lua` is often reformatted in the editor with `<space>fm`. Re-read it before editing so text matches.
- nvim-treesitter `main` only installs parsers; the `FileType` autocmd is what starts highlighting, indent and folding. It needs tree-sitter CLI ≥ 0.26.1, installed via `cargo install tree-sitter-cli --locked` (Homebrew's `/opt/homebrew/bin` precedes `~/.cargo/bin` on PATH, so a brew copy would shadow it).
- Filetype plugins re-add `formatoptions` flags, so option overrides per buffer belong in a `FileType` autocmd, not a global `vim.o` set.

## Verifying a change

Run Neovim headless and check for errors, then the health of whatever you touched:

```sh
nvim --headless +qa
nvim --headless +'checkhealth vim.pack' +qa   # or nvim-treesitter, telescope, mason, vim.lsp
```

For behaviour (a keymap, an LSP attach, formatting), open a scratch file headless and `print` the result from a `vim.defer_fn` callback, giving the server a few seconds to attach.
