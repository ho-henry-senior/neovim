return {
	{
		src = "https://github.com/CopilotC-Nvim/CopilotChat.nvim",
		name = "CopilotChat.nvim",
		dependencies = {
			{
				src = "https://github.com/nvim-lua/plenary.nvim",
				name = "plenary.nvim",
			},
		},
		opts = function()
			local mappings = require("CopilotChat.config.mappings")
			local quickfix = require("lib.quickfix")
			return {
				model = "auto",
				mappings = {
					quickfix_diffs = {
						callback = function(...)
							quickfix.title_new_list("Copilot Chat: diffs", mappings.quickfix_diffs.callback, ...)
						end,
					},
					quickfix_answers = {
						callback = function(...)
							quickfix.title_new_list("Copilot Chat: answers", mappings.quickfix_answers.callback, ...)
						end,
					},
				},
			}
		end,
		module = "CopilotChat",
		cmd = "CopilotChat",
		keys = {
			{
				lhs = "<leader>aa",
				desc = "Copilot explain buffer",
				callback = function()
					require("CopilotChat").ask("Explain this code", {
						sticky = { "#buffer" },
					})
				end,
			},
			{
				mode = "v",
				lhs = "<leader>aa",
				desc = "Copilot explain selection",
				callback = function()
					require("CopilotChat").ask("Explain this code")
				end,
			},
		},
	},
}
