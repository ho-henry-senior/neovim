local M = {}

function M.keys()
	return {
		{
			lhs = "<leader>ud",
			desc = "Diagnostics toggle",
			callback = function()
				require("snacks").toggle.diagnostics():toggle()
			end,
		},
		{
			lhs = "<leader>ut",
			desc = "Treesitter toggle",
			callback = function()
				require("snacks").toggle.treesitter():toggle()
			end,
		},
		{
			lhs = "<leader>ug",
			desc = "Indent guides toggle",
			callback = function()
				require("snacks").toggle.indent():toggle()
			end,
		},
	}
end

return M
