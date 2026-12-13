vim.g.markdown_recommended_style = 0

vim.filetype.add({
	extension = {
		env = "dotenv",
		txt = "markdown",
		njk = "nunjucks",
		mermaid = "mermaid",
		mmd = "mermaid",
		rest = "http", -- Neovim has no .rest detection; Kulala loads on ft=http
	},
	filename = {
		[".env"] = "dotenv",
		["env"] = "dotenv",
	},
	pattern = {
		["[jt]sconfig.*.json"] = "jsonc",
		["%.env%.[%w_.-]+"] = "dotenv",
	},
})
