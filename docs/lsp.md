# LSP

## Configured by Default

- Bash
- C# / .NET via Roslyn
- CSS / SCSS / LESS
- Harper for prose, spell, and style checks
- HTML
- JSON / JSONC
- Lua
- Markdown
- Pyright for Python type checking and navigation
- Ruff for Python linting, fixes, import sorting, and formatting
- Terraform
- TypeScript / JavaScript via TypeScript 7's native language server
- ESLint for JS / TS linting and fix-all support
- YAML

The per-server configs live under `lsp/`. Install commands are listed in [tooling.md](tooling.md).
The TypeScript server runs `tsc --lsp --stdio` and requires TypeScript 7 on Neovim's `PATH`.

## Availability Checks

- Opening a file whose enabled server executable is not in `PATH` shows a one-time warning per server per session.
- `:LspDoctor` lists every enabled server as attached to the current buffer, available, or missing. Run it after Node/nvm upgrades.
- Neovim itself warns when a server process crashes; `:checkhealth vim.lsp` shows details.

## Default LSP Mappings

These are the extra mappings this config adds on top of Neovim's built-in LSP behaviour.

- `gd`: go to definition. This enhances the built-in `gd`, which is a text search, not an LSP jump.
- `<leader>cl`: fix all
- `gai` / `gao`: incoming / outgoing call hierarchy

## Stock Neovim LSP Defaults

Not remapped here, so they transfer to any Neovim 0.11+ setup:

- `gra`: code action
- `grn`: rename
- `grr`: references
- `gri`: implementation
- `grt`: type definition
- `K`: hover

Diagnostic bracket motions are listed in [motions.md](motions.md).
