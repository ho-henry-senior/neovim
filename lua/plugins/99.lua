return {
	{
		src = "https://github.com/ThePrimeagen/99",
		name = "99",
		version = "c17422457027c913c76c75a921fca1e623d2678e",
		config = function()
			local _99 = require("99")
			local provider = setmetatable({}, { __index = _99.Providers.BaseProvider })

			function provider._get_provider_name()
				return "CopilotProvider"
			end

			function provider._get_default_model()
				return "auto"
			end

			function provider._build_command(_, query, context)
				return {
					"env",
					"COPILOT_HOME=" .. vim.fs.joinpath(vim.fn.stdpath("state"), "99-copilot"),
					"copilot",
					"--sync-session=off",
					"--model",
					context.model,
					"--allow-all-tools",
					"--add-dir",
					vim.fn.fnamemodify(vim.fs.dirname(context.tmp_file), ":p"),
					"--prompt",
					query,
				}
			end

			_99.Providers.CopilotProvider = provider
			_99.setup({
				provider = provider,
				tmp_dir = vim.fs.joinpath(vim.fn.stdpath("cache"), "99", vim.fn.sha256(vim.uv.cwd())),
			})
		end,
		keys = {
			{
				mode = "v",
				lhs = "<leader>9v",
				desc = "99 edit selection",
				callback = function()
					require("99").visual()
				end,
			},
			{
				lhs = "<leader>9s",
				desc = "99 search project",
				callback = function()
					require("99").search()
				end,
			},
			{
				lhs = "<leader>9c",
				desc = "99 implement change",
				callback = function()
					require("99").vibe()
				end,
			},
			{
				lhs = "<leader>9o",
				desc = "99 open previous request",
				callback = function()
					require("99").open()
				end,
			},
			{
				lhs = "<leader>9x",
				desc = "99 stop requests",
				callback = function()
					require("99").stop_all_requests()
				end,
			},
		},
	},
}
