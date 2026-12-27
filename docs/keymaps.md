# Keymaps

Canonical shortcut reference. Workflow notes live in [workflows.md](workflows.md), bracket motions live in [motions.md](motions.md), and Markdown behaviour lives in [markdown.md](markdown.md).

## Discoverability

- WhichKey covers most leader mappings: pause after `<leader>`.
- `<leader>?` shows buffer-local keymaps.
- Plugin-managed buffers often expose their own help on `?`.

## Core

| Mode | Shortcut | Action |
| --- | --- | --- |
| Normal / Visual | `j` / `k` | Move by display line when no count is given |
| Normal | `<C-h/j/k/l>` | Move between windows |
| Terminal | `<C-h/j/k/l>` | Move between windows from terminal mode |
| Terminal | `<Esc><Esc>` | Leave terminal insert mode |
| Normal / Terminal | `<C-/>` | Toggle floating terminal |
| Visual | `<A-j>` / `<A-k>` | Move selected lines down / up |
| Normal | `z0` | Fix spelling of word under cursor |

Native commands worth knowing instead of mappings:

| Mode | Command | Action |
| --- | --- | --- |
| Visual | `P` | Paste over the selection without overwriting the unnamed register |
| Normal | `:%y+` | Copy the entire file to the system clipboard |

## Completion

LSP and buffer suggestions appear while typing. The documentation popup opens
for the selected item when available.

| Insert-mode shortcut | Action |
| --- | --- |
| `<C-n>` / `<C-p>` | Select next / previous suggestion |
| `<C-y>` | Accept the selected suggestion |
| `<C-e>` | Dismiss suggestions |
| `<C-x><C-o>` | Request LSP completion |
| `<C-x><C-f>` | Complete a filename |
| `<Tab>` / `<S-Tab>` | Jump forward / backward through active snippet placeholders |

`<C-l>` still accepts an inline Copilot suggestion.

## Multi-cursor

| Mode | Shortcut | Action |
| --- | --- | --- |
| Normal | `Q` | Toggle a cursor at the current position |
| Normal / Visual | `zq{motion}` | Add cursors at repeated motion targets; Visual mode limits them to the selection |
| Visual | `Q` | Add a cursor on each selected line |
| Normal | `q=` | Toggle follow mode for cursor-relative motions |
| Normal | `<C-q>` | Clear cursors in the current buffer |
| Normal | `gQ` | Restore the previous cursors |

`<C-q>` clears cursors because native `<C-l>` is mapped to move to the right
split. In Neovim 0.13, `Q` no longer replays the last recorded macro; use
`@{register}` or `@@` for macros. See `:help multicursor` for details.

## Leader Groups

| Prefix | Group |
| --- | --- |
| `<leader>a` | AI |
| `<leader>b` | Buffers |
| `<leader>c` | Code |
| `<leader>f` | Paths |
| `<leader>fc` | Copy |
| `<leader>g` | Git |
| `<leader>m` | Markdown |
| `<leader>q` | Quickfix |
| `<leader>S` | Sessions |
| `<leader>r` | REST |
| `<leader>s` | Search |
| `<leader>u` | UI |

## AI

| Mode | Shortcut | Action |
| --- | --- | --- |
| Normal | `<leader>ac` | Open Copilot CLI in a vertical split |
| Normal / Visual | `<leader>aa` | Explain buffer or selection with Copilot Chat |
| Insert | `<C-l>` | Accept Copilot suggestion |
| Insert | `<M-]>` / `<M-[>` | Next / previous Copilot suggestion |
| Insert | `<C-]>` | Dismiss Copilot suggestion |
| Copilot panel | `R` | Refresh suggestions |

With the WezTerm config in [tooling.md](tooling.md), use Right Alt for the `<M-]>` / `<M-[>` Copilot keys; Left Alt composes characters.

### 99

99 runs through the Copilot CLI; submit a request from its buffer with `:w`.

| Mode | Shortcut | Action |
| --- | --- | --- |
| Visual | `<leader>av` | Edit selection |
| Normal | `<leader>ag` | Search project |
| Normal | `<leader>ai` | Implement change |
| Normal | `<leader>ao` | Open previous request |
| Normal | `<leader>ax` | Stop requests |

## Buffers

| Shortcut | Action |
| --- | --- |
| `<leader>bb` | Buffer picker |
| `<leader>bd` | Delete current buffer |
| `<leader>bh` | Delete hidden buffers |
| `<leader>bo` | Delete other buffers |

## Code, Diagnostics, and Formatting

| Shortcut | Action |
| --- | --- |
| `<leader>cf` | Format buffer |
| `<leader>cl` | LSP fix all |
| `<leader>qd` | All diagnostics to quickfix |
| `<leader>qe` | Errors to quickfix |

## Files and Search

| Shortcut | Action |
| --- | --- |
| `<leader><space>` | File finder |
| `<leader>e` | File explorer |
| `<leader>fcf` | Copy full file path |
| `<leader>fcn` | Copy file name |
| `<leader>fcr` | Copy relative path |
| `<leader>sg` | Search project |
| `<leader>sw` | Search project for word or selection |
| `<leader>sb` | Search buffer |
| `<leader>sr` | Search and replace |

## Git

| Mode | Shortcut | Action |
| --- | --- | --- |
| Normal / Operator / Visual | `ih` | Select hunk |
| Normal | `<leader>gf` | Current file history in log picker |
| Normal | `<leader>gg` | Open LazyGit |
| Normal | `<leader>gl` | Git log picker |
| Normal | `<leader>gL` | Git log for current line |
| Normal / Visual | `<leader>gr` | Open file or selection in remote |
| Normal | `<leader>qg` | Git diff files to quickfix |
| Normal | `<leader>qh` | Current buffer hunks to quickfix |
| Normal | `<leader>qH` | All open buffer hunks to quickfix |

## Just

| Shortcut | Action |
| --- | --- |
| `<leader>j` | Just |

## Markdown

| Mode | Shortcut | Action |
| --- | --- | --- |
| Normal | `<leader>mt` | Toggle inline Markdown rendering |
| Normal | `<leader>mp` | Toggle browser Markdown preview |
| Normal | `<leader>mm` | Preview current Mermaid file or code fence |
| Normal | `gf` | Follow local inline Markdown link |

## REST

Kulala uses `<leader>r` as its global keymap prefix for `.http` and `.rest` buffers.

## Sessions

Start `nvim` in a project directory with no file arguments to restore the last session for that directory.

| Shortcut | Action |
| --- | --- |
| `<leader>Sc` | Clear project session |

## Treesitter Text Objects

| Shortcut | Object |
| --- | --- |
| `af` / `if` | Function outer / inner |
| `ac` / `ic` | Class outer / inner |
| `aa` / `ia` | Parameter outer / inner |
| `ad` | Comment |
| `as` | Statement |

## UI

| Shortcut | Action |
| --- | --- |
| `<leader>n` | Notification history |
| `<leader>ud` | Diagnostics toggle |
| `<leader>uv` | Diagnostic virtual text toggle |
| `<leader>ua` | Tabline toggle |
| `<leader>ut` | Treesitter toggle |
| `<leader>ug` | Indent guides toggle |
| `<leader>uC` | Pick colorscheme |
| `<leader>uf` | Autoformat toggle |
| `<leader>ur` | Clear search highlight and refresh |
