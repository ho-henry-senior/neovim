-- LSP
local augroup = require("lib.utils").augroup

vim.lsp.config("*", {
	flags = {
		-- Work around a Neovim 0.12.x incremental sync assertion when quickfix
		-- buffers are rewritten by vim.fn.setqflist()/Snacks picker actions.
		allow_incremental_sync = false,
	},
})

local lsp_excluded_buftypes = {
	nofile = true,
	prompt = true,
	quickfix = true,
	terminal = true,
}

local lsp_excluded_filetypes = {
	qf = true,
	snacks_input = true,
	snacks_picker_input = true,
	snacks_picker_list = true,
	snacks_terminal = true,
}

local function lsp_is_excluded_buffer(buf)
	return lsp_excluded_buftypes[vim.bo[buf].buftype] or lsp_excluded_filetypes[vim.bo[buf].filetype]
end

local default_keymaps = {
	{
		keys = "<leader>cl",
		func = function()
			if vim.fn.exists(":LspOxlintFixAll") > 0 then
				vim.cmd("LspOxlintFixAll")
			elseif vim.fn.exists(":LspEslintFixAll") > 0 then
				vim.cmd("LspEslintFixAll")
			else
				vim.lsp.buf.code_action({
					apply = true,
					context = { only = { "source.fixAll" }, diagnostics = {} },
				})
			end
		end,
		desc = "LSP fix all",
	},
	{ keys = "gd", func = vim.lsp.buf.definition, desc = "Goto definition", has = "definitionProvider" },
}

vim.api.nvim_create_autocmd("LspAttach", {
	group = augroup("lsp_attach"),
	callback = function(args)
		local client = vim.lsp.get_client_by_id(args.data.client_id)
		local buf = args.buf
		if client then
			if lsp_is_excluded_buffer(buf) then
				vim.lsp.buf_detach_client(buf, client.id)
				return
			end

			if client.name == "ruff" then
				client.server_capabilities.hoverProvider = false
			end

			if client:supports_method("textDocument/completion") then
				vim.lsp.completion.enable(true, client.id, buf, { autotrigger = true })
			end

			if client:supports_method(vim.lsp.protocol.Methods.textDocument_inlayHint) then
				vim.lsp.inlay_hint.enable(true, { bufnr = buf })

				if not vim.b[buf].inlay_hints_autocmd_set then
					vim.api.nvim_create_autocmd("InsertEnter", {
						buf = buf,
						callback = function()
							vim.lsp.inlay_hint.enable(false, { bufnr = buf })
						end,
					})
					vim.api.nvim_create_autocmd("InsertLeave", {
						buf = buf,
						callback = function()
							vim.lsp.inlay_hint.enable(true, { bufnr = buf })
						end,
					})
					vim.b[buf].inlay_hints_autocmd_set = true
				end
			end

			if client:supports_method("textDocument/documentColor") then
				vim.lsp.document_color.enable(true, {
					bufnr = buf,
					style = "virtual",
				})
			end

			for _, km in ipairs(default_keymaps) do
				-- Only bind if there's no `has` requirement, or the server supports it
				if not km.has or client.server_capabilities[km.has] then
					vim.keymap.set(km.mode or "n", km.keys, km.func, { buf = buf, desc = "LSP: " .. km.desc, nowait = km.nowait })
				end
			end
		end
	end,
})

local enabled_servers = {
	"bash_ls", -- Bash
	"roslyn_ls", -- C# / .NET
	"css_ls", -- CSS
	"html_ls", -- HTML
	"json_ls", -- JSON
	"lua_ls", -- Lua
	"marksman_ls", -- Markdown
	"pyright_ls", -- Python
	"ruff", -- Python linting and Ruff code actions
	"terraform_ls", -- Terraform
	"eslint_ls", -- JS / TS linting
	"ts_ls", -- JS / TS
	"yaml_ls", -- YAML
}

vim.lsp.enable(enabled_servers)

-- Warn when an enabled server's executable is missing, once per server per session.
local warned_missing = {}

local function server_command(name)
	local cmd = vim.lsp.config[name] and vim.lsp.config[name].cmd
	if type(cmd) == "table" and type(cmd[1]) == "string" then
		return cmd[1]
	end
end

local function server_serves_filetype(name, filetype)
	local filetypes = vim.lsp.config[name] and vim.lsp.config[name].filetypes
	return filetypes ~= nil and vim.tbl_contains(filetypes, filetype)
end

vim.api.nvim_create_autocmd("FileType", {
	group = augroup("lsp_missing_server"),
	callback = function(args)
		if lsp_is_excluded_buffer(args.buf) then
			return
		end
		for _, name in ipairs(enabled_servers) do
			local executable = server_command(name)
			if
				executable
				and not warned_missing[name]
				and server_serves_filetype(name, args.match)
				and vim.fn.executable(executable) == 0
			then
				warned_missing[name] = true
				vim.notify(("LSP %s unavailable: '%s' not found in PATH"):format(name, executable), vim.log.levels.WARN)
			end
		end
	end,
})

vim.api.nvim_create_user_command("LspDoctor", function()
	local lines = {}
	local attached = {}
	for _, client in ipairs(vim.lsp.get_clients({ bufnr = 0 })) do
		attached[client.name] = true
	end
	for _, name in ipairs(enabled_servers) do
		local executable = server_command(name)
		local status
		if attached[name] then
			status = "attached to this buffer"
		elseif executable and vim.fn.executable(executable) == 0 then
			status = ("MISSING (%s not in PATH)"):format(executable)
		else
			status = "available, not attached to this buffer"
		end
		table.insert(lines, ("%-14s %s"):format(name, status))
	end
	vim.notify(table.concat(lines, "\n"), vim.log.levels.INFO, { title = "LspDoctor" })
end, { desc = "Report LSP server availability" })
