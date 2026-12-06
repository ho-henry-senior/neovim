# Neovim upstream review

Reviewed 2026-12-02 against the repository's goal of staying close to stock
Neovim 0.12 while keeping plugins only where they still add value. The
installed version is **Neovim 0.12.7**.

## Recommendation

No config change is currently required specifically for 0.12.7. The config
already uses the 0.12-era APIs and built-in package manager, and
`:checkhealth vim.deprecated` reports no deprecated functions.

One behavior is worth checking in normal use after the upgrade: Neovim 0.12.7
now starts array-form LSP commands with the configured `root_dir` as their
working directory when `cmd_cwd` is unset, falling back to Neovim's working
directory. This affects the configured language servers, but the current
workspace roots appear intentional; set `cmd_cwd` only if a server is observed
to require the old editor-working-directory behavior. Source:
[0.12.7 LSP working-directory change](https://github.com/neovim/neovim/commit/3bdab81b34c12a4d48e8ff0eb571208d437a99fb)
and [implementation](https://github.com/neovim/neovim/blob/v0.12.7/runtime/lua/vim/lsp/client.lua#L483-L492).

## 0.12.7 changes relevant to this config

- The `vim.secure` changes reject paths containing control characters. No
  corresponding path or trust customization is present in this config; only
  investigate if a project path is rejected. Sources:
  [545d7166](https://github.com/neovim/neovim/commit/545d7166adb256ad6b20b014b93609dd74bebd31)
  and
  [ff84b4f7](https://github.com/neovim/neovim/commit/ff84b4f75fd3ee989cb1829703bb4bebc5789563).
- Pull diagnostics now refresh in a case involving servers that support both
  document and workspace diagnostics. This is not sufficient evidence to
  remove the Roslyn-specific explicit diagnostic refresh or the global
  incremental-sync workaround; retest either workaround against its original
  failure before changing it. Source:
  [44d91920](https://github.com/neovim/neovim/commit/44d9192008f3d761f88864a16548d8c9b746bc50).

The full tagged [0.12.7 news](https://github.com/neovim/neovim/blob/v0.12.7/runtime/doc/news.txt)
also includes changes accumulated since 0.11, not just changes introduced in
0.12.7. Relevant 0.12 migration details include diagnostic API removals and
LSP API changes
([news: diagnostics and LSP](https://github.com/neovim/neovim/blob/v0.12.7/runtime/doc/news.txt#L25-L70)).
This config already uses the new diagnostic configuration and LSP APIs.

## Design choices

- Keep the local `vim.pack` helper: Neovim's built-in package manager remains
  the base, and the helper adds the lazy triggers needed by this config.
- Keep Blink for now: native completion improvements make it reasonable to
  reassess later, but switching completion engines is a workflow choice, not
  an upgrade requirement.
- Keep the explicit LSP mappings and Treesitter plugin: neither is made
  redundant by this patch release.

These choices align with Neovim's
[charter](https://neovim.io/charter/) and
[roadmap](https://neovim.io/roadmap/), which emphasize extensibility and
first-class Lua while describing the 0.12 built-in UI improvements as
optional and `ui2` as experimental.

## Verification

- `nvim --version` reports 0.12.7.
- `just check` passes with the configured plugins.
- `stylua --check .` passes.
- `:checkhealth vim.deprecated` reports no deprecated functions detected.
