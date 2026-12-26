require("vim._core.ui2").enable({ enable = true })

local M = {}

local capture_var = "_nvim_config_message_log"

function M.log()
	local state_dir = vim.fn.stdpath("state")
	vim.fn.mkdir(state_dir, "p")

	vim.g[capture_var] = nil
	vim.cmd("redir => g:" .. capture_var)
	vim.cmd("silent messages")
	vim.cmd("redir END")

	local messages = vim.g[capture_var]
	vim.g[capture_var] = nil
	if type(messages) ~= "string" or not messages:match("%S") then
		vim.notify("No messages to log", vim.log.levels.INFO)
		return
	end

	local path = vim.fs.joinpath(state_dir, "messages.log")
	local lines = vim.split(messages, "\n", { trimempty = true })
	table.insert(lines, 1, ("--- %s ---"):format(os.date("%Y-%m-%d %H:%M:%S")))

	if vim.fn.writefile(lines, path, "a") ~= 0 then
		error("Failed to append Neovim messages to " .. path)
	end

	vim.notify("Logged Neovim messages to " .. path, vim.log.levels.INFO)
end

vim.api.nvim_create_user_command("LogMessages", M.log, {
	desc = "Append message history to the Neovim state log",
})

return M
