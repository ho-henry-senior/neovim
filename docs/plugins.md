# Plugins

Plugin installation and loading is handled by a small local helper in `lua/lib/pack.lua` on top of Neovim's built-in `vim.pack`.

Each configured plugin has a top-level file in `lua/plugins/`. See the header comment in `lua/lib/pack.lua` for the full spec shape (`src`/`name`/`version`, `dependencies`, `event`/`ft`/`cmd`/`keys`, `opts`/`module`, `init`, `config`).

Buffer-local and dynamic mappings stay in plugin callbacks such as `on_attach`, special-buffer setup, or plugin UI creation hooks.

External tool wrappers live under `lua/integrations/`. The Just runner is documented in [just.md](just.md).

## Startup Optimisations

Use `just profile` to write a startup profile before and after startup changes.

Current startup notes:

- `keys` count as lazy-loading triggers in `lua/lib/pack.lua`.
- Key-only plugin specs have been reviewed; none currently need to opt out of key-triggered lazy loading.
- `gitsigns.nvim` loads eagerly so its configured opts override the plugin's own startup setup.
- `conform.nvim` loads on `BufReadPre`/`BufNewFile` and after session restore, with `<leader>cf` as a manual formatting trigger.
- `nvim-treesitter-textobjects` loads when its textobject mappings are first used.

## Editing and Completion

- **Native completion** — automatic LSP and buffer suggestions, with filename completion on demand. See [keymaps.md](keymaps.md#completion).
- **[conform.nvim](https://github.com/stevearc/conform.nvim)** — formatting runner; picks formatters by filetype and handles format-on-save.
- **[kulala.nvim](https://github.com/mistweaverco/kulala.nvim)** — REST client for `.http` and `.rest` files; runs requests and shows responses without leaving Neovim.
- **[nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter)** — Treesitter parsers for syntax highlighting, folding, and structured editing.
- **[nvim-treesitter-textobjects](https://github.com/nvim-treesitter/nvim-treesitter-textobjects)** — structural motions and textobjects on top of Treesitter: functions, classes, parameters, loops, and statements.

## AI

- **[99](https://github.com/ThePrimeagen/99)** — selection editing and agentic project workflows using a custom Copilot CLI provider. The pinned version uses `--allow-all-tools`, so Copilot can edit files and run commands without confirmation; path and organization restrictions still apply. Install and authenticate the Copilot CLI separately with `copilot login`. 99 uses `stdpath("state")/99-copilot` as a separate Copilot home and disables session sync, keeping its locally saved sessions out of the usual history. Personal Copilot settings, instructions, and plugins in the usual home are not inherited; separate authentication may be required.
- **[copilot.lua](https://github.com/zbirenbaum/copilot.lua)** — inline GitHub Copilot suggestions in insert mode.
- **[CopilotChat.nvim](https://github.com/CopilotC-Nvim/CopilotChat.nvim)** — chat and explain-this-code workflows on top of Copilot.
- **[plenary.nvim](https://github.com/nvim-lua/plenary.nvim)** — utility library required by CopilotChat.

## Navigation, Search, and UI

- **matchit** — Neovim's built-in runtime package; extends `%` to match language keywords and other structural pairs. See [motions.md](motions.md).
- **[snacks.nvim](https://github.com/folke/snacks.nvim)** — the main UI and workflow plugin; provides the file picker, grep, explorer, terminal, notifications, and toggles. The dashboard, animations, smooth scrolling, and custom status column are intentionally disabled.
- **[which-key.nvim](https://github.com/folke/which-key.nvim)** — shows leader key groups and mapping hints after a short pause.
- **[lualine.nvim](https://github.com/nvim-lualine/lualine.nvim)** — statusline, tabline, and per-window labels for splits. See [ui.md](ui.md).
- **[nvim-web-devicons](https://github.com/nvim-tree/nvim-web-devicons)** — file type icons used by snacks and lualine.

## Git and Refactoring

- **[gitsigns.nvim](https://github.com/lewis6991/gitsigns.nvim)** — gutter hunk markers, inline blame, and hunk-level staging and resetting.
- **[grug-far.nvim](https://github.com/MagicDuck/grug-far.nvim)** — project-wide search and replace with a persistent UI.

## Writing and Markdown

- **[render-markdown.nvim](https://github.com/MeanderingProgrammer/render-markdown.nvim)** — inline rendering for Markdown headings, callouts, code blocks, checkboxes, and tables. See [markdown.md](markdown.md).
- **[markdown-preview.nvim](https://github.com/iamcco/markdown-preview.nvim)** — browser preview for Markdown documents.
