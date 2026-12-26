return {
	{
		src = "https://github.com/nvim-treesitter/nvim-treesitter",
		name = "nvim-treesitter",
		version = "main",
		config = function()
			local augroup = require("lib.utils").augroup
			local treesitter_runtime = vim.fn.stdpath("data") .. "/site/pack/core/opt/nvim-treesitter/runtime"
			if not vim.tbl_contains(vim.opt.runtimepath:get(), treesitter_runtime) then
				vim.opt.runtimepath:append(treesitter_runtime)
			end

			require("nvim-treesitter").setup({})
			vim.api.nvim_create_autocmd("User", {
				pattern = "TSUpdate",
				callback = function()
					require("nvim-treesitter.parsers").jinja = {
						install_info = {
							url = "https://github.com/bennypowers/tree-sitter-jinja-dialects",
							queries = "queries",
						},
					}
				end,
			})
			vim.treesitter.language.register("jinja", { "nunjucks" })
			local jinja_highlights = vim.fn.stdpath("data") .. "/site/queries/jinja/highlights.scm"
			if vim.fn.filereadable(jinja_highlights) == 1 then
				-- The bundled legacy Jinja query inherits syntax for a different grammar.
				vim.treesitter.query.set("jinja", "highlights", table.concat(vim.fn.readfile(jinja_highlights), "\n"))
			end
			require("nvim-treesitter").install({
				"bash",
				"css",
				"c_sharp",
				"diff",
				"dockerfile",
				"gitcommit",
				"gitignore",
				"html",
				"ini",
				"javascript",
				"jsdoc",
				"json",
				"lua",
				"luadoc",
				"luap",
				"make",
				"markdown",
				"markdown_inline",
				"mermaid",
				"nginx",
				"python",
				"query",
				"regex",
				"scss",
				"sql",
				"terraform",
				"toml",
				"tsx",
				"typescript",
				"vim",
				"vimdoc",
				"xml",
				"yaml",
			})

			vim.api.nvim_create_autocmd("PackChanged", {
				desc = "Handle nvim-treesitter updates",
				group = augroup("treesitter_pack_changed_update_handler"),
				callback = function(event)
					if event.data.kind == "update" and event.data.spec.name == "nvim-treesitter" then
						local ok = pcall(vim.cmd, "TSUpdate")
						if ok then
							vim.notify("TSUpdate completed successfully!", vim.log.levels.INFO)
						else
							vim.notify("TSUpdate command not available yet, skipping", vim.log.levels.WARN)
						end
					end
				end,
			})

			if not vim.tbl_contains(require("nvim-treesitter").get_installed(), "jinja") then
				require("nvim-treesitter").install({ "jinja" })
			end

			local SKIP_FT = {
				[""] = true,
				qf = true,
				help = true,
				man = true,
				notify = true,
				snacks_notif = true,
				snacks_notif_history = true,
				snacks_picker_list = true,
				snacks_picker_input = true,
				snacks_input = true,
				snacks_terminal = true,
				gitcommit = true,
				gitrebase = true,
				lspinfo = true,
				checkhealth = true,
				startuptime = true,
				["grug-far"] = true,
			}

			local function start_treesitter(buf)
				local ft = vim.bo[buf].filetype
				if SKIP_FT[ft] then
					return
				end

				local ok = pcall(vim.treesitter.start, buf)
				if not ok then
					return
				end

				for _, win in ipairs(vim.fn.win_findbuf(buf)) do
					vim.wo[win].foldmethod = "expr"
					vim.wo[win].foldexpr = "v:lua.vim.treesitter.foldexpr()"
				end

				vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
			end

			local function start_loaded_buffers()
				for _, buf in ipairs(vim.api.nvim_list_bufs()) do
					if vim.api.nvim_buf_is_loaded(buf) then
						start_treesitter(buf)
					end
				end
			end

			local group = augroup("treesitter_start")

			vim.api.nvim_create_autocmd("FileType", {
				group = group,
				pattern = { "*" },
				callback = function(event)
					start_treesitter(event.buf)
				end,
			})

			vim.api.nvim_create_autocmd("SessionLoadPost", {
				group = group,
				callback = function()
					vim.schedule(start_loaded_buffers)
				end,
			})

			vim.schedule(start_loaded_buffers)
		end,
	},
}
