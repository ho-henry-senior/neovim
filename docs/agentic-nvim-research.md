# agentic.nvim

## Summary

[agentic.nvim](https://github.com/carlos-algms/agentic.nvim) is a Neovim chat client for agents using the Agent Client Protocol (ACP), rather than an agent/provider itself. It supports provider-specific capabilities, context attachments, tool approvals, diff previews, and concurrent sessions. [README](https://github.com/carlos-algms/agentic.nvim/blob/cbc1fc974aca2891fe3e50c37e0f9458de3bef79/README.md#L9-L29) [Features](https://github.com/carlos-algms/agentic.nvim/blob/cbc1fc974aca2891fe3e50c37e0f9458de3bef79/README.md#L123-L165)

It requires Neovim 0.11+ and a separately installed ACP provider CLI. Its default is `claude-agent-acp`; the documented Copilot provider invokes `copilot --acp --stdio`. [Requirements](https://github.com/carlos-algms/agentic.nvim/blob/cbc1fc974aca2891fe3e50c37e0f9458de3bef79/README.md#L213-L219) [Provider defaults](https://github.com/carlos-algms/agentic.nvim/blob/cbc1fc974aca2891fe3e50c37e0f9458de3bef79/lua/agentic/config_default.lua#L358-L366) [Copilot config](https://github.com/carlos-algms/agentic.nvim/blob/cbc1fc974aca2891fe3e50c37e0f9458de3bef79/lua/agentic/config_default.lua#L413-L420)

### Using Copilot CLI as the provider

Install Copilot CLI separately only if it is not already installed; the documented npm installation requires Node.js 22+. Select `provider = "copilot-acp"` in Agentic's config and make sure `copilot` is on `PATH` (or configure its absolute path). Agentic starts it as `copilot --acp --stdio`. Authenticate with the existing CLI login (`copilot login` or `/login`); Agentic reuses the CLI credentials. The Agentic README requires Neovim 0.11+ but does not state a minimum Copilot CLI version. [Install](https://docs.github.com/en/copilot/how-tos/copilot-cli/set-up-copilot-cli/install-copilot-cli) [Authenticate](https://docs.github.com/en/copilot/how-tos/copilot-cli/set-up-copilot-cli/authenticate-copilot-cli) [Provider config](https://github.com/carlos-algms/agentic.nvim/blob/cbc1fc974aca2891fe3e50c37e0f9458de3bef79/README.md#L366-L371) [Provider command](https://github.com/carlos-algms/agentic.nvim/blob/cbc1fc974aca2891fe3e50c37e0f9458de3bef79/lua/agentic/config_default.lua#L413-L420) [Requirements](https://github.com/carlos-algms/agentic.nvim/blob/cbc1fc974aca2891fe3e50c37e0f9458de3bef79/README.md#L213-L219)

## Fit for this config

This config already has Copilot Chat (`lua/plugins/copilot-chat.lua`), inline Copilot (`lua/plugins/copilot.lua`), and 99 using a custom Copilot CLI provider (`lua/plugins/99.lua`). So agentic.nvim would overlap with the chat/agent UI rather than fill an obvious missing capability. It is worth trying if ACP support, multiple providers, or explicit tool approvals are valuable; otherwise it adds another UI to maintain. The current 99 invocation uses `--allow-all-tools`, whereas agentic.nvim documents approval flows. [Tool approvals and other features](https://github.com/carlos-algms/agentic.nvim/blob/cbc1fc974aca2891fe3e50c37e0f9458de3bef79/README.md#L123-L165)

The config's local plugin loader accepts declarative specs with `opts`, `config`, dependencies, and lazy key/command triggers (`lua/lib/pack.lua`), so the plugin's setup model is structurally compatible. Its ACP provider CLI is an additional external requirement, and the documented Copilot ACP command differs from the custom command and isolated `COPILOT_HOME` used by 99; decide whether those workflows should share or separate credentials/session state before adopting it.

## Possible Keybinding Replacements

These are workflow suggestions, not existing Agentic mappings:

| Current mapping | Agentic workflow | Difference |
| --- | --- | --- |
| `<leader>aa` (normal/visual) | Add current file or selection to context, then ask “Explain this code.” | Context attachment is available, but the explanation prompt is a separate action. [Context API](https://github.com/carlos-algms/agentic.nvim/blob/cbc1fc974aca2891fe3e50c37e0f9458de3bef79/lua/agentic/init.lua#L117-L123) |
| `<leader>ac` | `open()` or `toggle()` the Agentic chat sidebar. | Replaces the vertical Copilot CLI terminal with a chat UI. [Options](https://github.com/carlos-algms/agentic.nvim/blob/cbc1fc974aca2891fe3e50c37e0f9458de3bef79/README.md#L669-L679) |
| `<leader>av` (visual) | Add the selection to context and ask the agent to edit it. | Agent-driven edits/approvals differ from 99's selection-edit workflow. [Features](https://github.com/carlos-algms/agentic.nvim/blob/cbc1fc974aca2891fe3e50c37e0f9458de3bef79/README.md#L141-L147) |
| `<leader>ag` | Ask the agent to search the project, or use Agentic's file picker to attach files. | Approximate: the file picker is not equivalent to 99's project search results/quickfix locations. [File picker](https://github.com/carlos-algms/agentic.nvim/blob/cbc1fc974aca2891fe3e50c37e0f9458de3bef79/README.md#L951-L962) |
| `<leader>ai` | Ask the agent to implement the change; review approvals and diffs. | Interactive tool-driven workflow rather than 99's request/result flow. [Diff preview](https://github.com/carlos-algms/agentic.nvim/blob/cbc1fc974aca2891fe3e50c37e0f9458de3bef79/README.md#L908-L934) |
| `<leader>ao` | Select a live session or restore one from provider history. | Provider history restoration depends on provider support and differs from reopening 99's prior request. [Sessions](https://github.com/carlos-algms/agentic.nvim/blob/cbc1fc974aca2891fe3e50c37e0f9458de3bef79/README.md#L656-L664) |
| `<leader>ax` | Stop generation or tool execution in the current session. | Does not match 99's stop-all-requests behavior. [API](https://github.com/carlos-algms/agentic.nvim/blob/cbc1fc974aca2891fe3e50c37e0f9458de3bef79/lua/agentic/init.lua#L227-L236) |

## Maintenance snapshot

As of 2026-12-28, the upstream repository was active: its latest cited commit was 2026-12-22, and the most recent cited CI run succeeded across Neovim 0.11.5, 0.12.1, and nightly. [Latest commit](https://github.com/carlos-algms/agentic.nvim/commit/cbc1fc974aca2891fe3e50c37e0f9458de3bef79) [CI run](https://github.com/carlos-algms/agentic.nvim/actions/runs/51066664219) [CI matrix](https://github.com/carlos-algms/agentic.nvim/blob/cbc1fc974aca2891fe3e50c37e0f9458de3bef79/.github/workflows/pr-check.yml#L102-L108)

One documented limitation: the multi-file diff chat view can show all changed files while the file-buffer preview shows only the first. [Diff behavior](https://github.com/carlos-algms/agentic.nvim/blob/cbc1fc974aca2891fe3e50c37e0f9458de3bef79/README.md#L927-L940)
