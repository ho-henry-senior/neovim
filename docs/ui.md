# UI

## Messages

The experimental Neovim ui2 interface is enabled for messages and the command line.
Press `g<` in Normal mode to open message history, and `q` to close it.

## Statusline

A single global statusline at the bottom of the window. It shows:

- current mode
- repository name, git branch, diff summary, and diagnostics
- current file
- filetype, encoding, file format, and active LSP servers
- cursor position and scroll progress

## Tabline

Tabs are shown in the tabline when more than one tab is open. The active tab uses `StatusLine` highlighting; inactive tabs use `StatusLineNC`. This makes the active tab visually distinct without needing custom colours.

## Winbar

A per-window label appears above each split when the current tab has more than one normal window open. Single-window editing gets no winbar. Inactive splits are dimmed relative to the active one.
