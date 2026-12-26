--- diagnostic settings
local map = vim.keymap.set
local utils = require("lib.utils")
local get_hl = utils.get_hl
local blend_colors = utils.blend_colors

local line_alphas = { Error = 0.20, Warn = 0.15, Info = 0.10, Hint = 0.10 }

local function apply_diagnostic_line_highlights()
	local normal = get_hl("Normal")
	if not normal.bg then
		return
	end

	for name, alpha in pairs(line_alphas) do
		local color = get_hl("Diagnostic" .. name).fg or normal.fg
		if color then
			vim.api.nvim_set_hl(0, "Diagnostic" .. name .. "Line", { bg = blend_colors(normal.bg, color, alpha) })
		end
	end
end

apply_diagnostic_line_highlights()
vim.api.nvim_create_autocmd("ColorScheme", {
	group = utils.augroup("diagnostic_line_highlights"),
	callback = function()
		vim.schedule(apply_diagnostic_line_highlights)
	end,
})

local sev = vim.diagnostic.severity

vim.diagnostic.config({
	-- keep underline & severity_sort on for quick scanning
	underline = true,
	severity_sort = true,
	update_in_insert = false, -- less flicker

	float = {
		border = "rounded",
		source = true,
	},

	-- keep signs & virtual text, but tune them as you like
	signs = {
		text = {
			[sev.ERROR] = " ",
			[sev.WARN] = " ",
			[sev.INFO] = " ",
			[sev.HINT] = "󰌵 ",
		},
	},
	virtual_text = {
		spacing = 4,
		source = "if_many",
		prefix = "●",
	},

	linehl = {
		[sev.ERROR] = "DiagnosticErrorLine",
	},

	-- Applies to the native ]d / [d mappings and to the severity jumps below.
	jump = {
		on_jump = function(diagnostic, bufnr)
			if diagnostic then
				vim.diagnostic.open_float({ bufnr = bufnr, scope = "cursor", focus = false })
			end
		end,
	},
})

-- diagnostic keymaps
-- ]d / [d are Neovim defaults; the jump config above adds the float to them.
local diagnostic_goto = function(next, severity)
	severity = vim.diagnostic.severity[severity]
	return function()
		vim.diagnostic.jump({ count = (next and 1 or -1) * vim.v.count1, severity = severity })
	end
end
map("n", "]e", diagnostic_goto(true, "ERROR"), { desc = "Next Error" })
map("n", "[e", diagnostic_goto(false, "ERROR"), { desc = "Prev Error" })
map("n", "]w", diagnostic_goto(true, "WARN"), { desc = "Next Warning" })
map("n", "[w", diagnostic_goto(false, "WARN"), { desc = "Prev Warning" })

map("n", "<leader>qd", function()
	vim.diagnostic.setqflist({ open = true, title = "Diagnostics: all" })
end, { desc = "All diagnostics → quickfix" })

map("n", "<leader>qe", function()
	vim.diagnostic.setqflist({ open = true, severity = vim.diagnostic.severity.ERROR, title = "Diagnostics: errors" })
end, { desc = "Errors → quickfix" })

map("n", "<leader>uv", function()
	local vt = vim.diagnostic.config().virtual_text
	vim.diagnostic.config({ virtual_text = not vt })
end, { desc = "LSP text toggle" })
