local explorer_key = vim.fn.keytrans(vim.api.nvim_replace_termcodes("<leader>e", true, true, true))
local finder_key = vim.fn.keytrans(vim.api.nvim_replace_termcodes("<leader><space>", true, true, true))
local ai_key = vim.fn.keytrans(vim.api.nvim_replace_termcodes("<leader>a", true, true, true))

return {
	{
		src = "https://github.com/folke/which-key.nvim",
		name = "which-key.nvim",
		opts = {
			preset = "classic",
			delay = 500,
			icons = { mappings = false },
			sort = {
				"local",
				"order",
				"group",
				function(item)
					if item.node.keys == explorer_key then
						return 0
					elseif item.node.keys == finder_key then
						return 1
					elseif item.node.parent and item.node.parent.keys == ai_key and item.desc:match("^99 ") then
						return 3
					end
					return 2
				end,
				"alphanum",
				"mod",
			},
		},
		config = function(spec, opts)
			local wk = require("which-key")

			wk.setup(opts)

			wk.add({
				{ "<leader>a", group = "ai" },
				{ "<leader>q", group = "quickfix" },
				{ "<leader>b", group = "buffers" },
				{ "<leader>c", group = "code" },
				{ "<leader>f", group = "paths" },
				{ "<leader>fc", group = "copy" },
				{ "<leader>g", group = "git" },
				{ "<leader>m", group = "markdown" },
				{ "<leader>S", group = "session" },
				{ "<leader>r", group = "rest" },
				{ "<leader>s", group = "search" },
				{ "<leader>u", group = "ui" },
			})

			wk.add({
				mode = "x",
				{ "<leader>a", group = "ai" },
				{ "<leader>m", group = "markdown" },
				{ "<leader>s", group = "search" },
			})

			wk.add({
				{ "gx", desc = "Open with system app" },

				{
					"<leader>?",
					function()
						wk.show({ global = false })
					end,
					desc = "Buffer keymaps",
				},
			})
		end,
	},
}
