# Tree-sitter Jinja dialects

[tree-sitter-jinja-dialects](https://github.com/bennypowers/tree-sitter-jinja-dialects)
provides a shared Tree-sitter grammar for Jinja2, Nunjucks, Twig, Tera, Inja,
and Django templates. It is not a dialect-specific validator.
[Source](https://github.com/bennypowers/tree-sitter-jinja-dialects/blob/4f832fe6feeae8c9e5963d835bec0272a8331b47/README.md#L6-L19)

The template-first grammar parses template constructs and treats surrounding
content as text. Its injection query passes combined text nodes to an HTML
parser; raw-block contents are not matched by that query.
[Grammar](https://github.com/bennypowers/tree-sitter-jinja-dialects/blob/4f832fe6feeae8c9e5963d835bec0272a8331b47/grammar.js#L26-L53)
[Injection](https://github.com/bennypowers/tree-sitter-jinja-dialects/blob/4f832fe6feeae8c9e5963d835bec0272a8331b47/queries/injections.scm#L1-L3)
[Raw blocks](https://github.com/bennypowers/tree-sitter-jinja-dialects/blob/4f832fe6feeae8c9e5963d835bec0272a8331b47/grammar.js#L179-L183)

This config maps `.njk` to `nunjucks` and registers the `jinja` parser for that
filetype. The HTML language server is configured for `html`, not `nunjucks`.
See `lua/config/options/filetypes.lua`, `lua/plugins/nvim-treesitter.lua`, and
`lsp/html_ls.lua`.
