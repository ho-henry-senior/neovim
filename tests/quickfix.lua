local ok, err = pcall(function()
	local quickfix = require("lib.quickfix")
	local function current()
		return vim.fn.getqflist({ id = 0, nr = 0, title = 0, items = 0 })
	end

	quickfix.set_items("first", { { filename = "first.lua", lnum = 1, text = "first" } }, { open = false })
	local first = current()
	quickfix.set_items("second", { { filename = "second.lua", lnum = 2, text = "second" } }, { open = false })
	assert(current().nr == first.nr + 1 and vim.fn.getqflist({ id = first.id, title = 0 }).title == "first")
	quickfix.title_new_list("should not rename", function() end)
	assert(current().title == "second")

	local ns = vim.api.nvim_create_namespace("quickfix-title-test")
	local buf = vim.api.nvim_get_current_buf()
	vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "first", "second" })
	vim.diagnostic.set(ns, buf, {
		{ lnum = 0, col = 0, message = "error", severity = vim.diagnostic.severity.ERROR },
		{ lnum = 1, col = 0, message = "warning", severity = vim.diagnostic.severity.WARN },
	})
	vim.fn.maparg(" qd", "n", false, true).callback()
	local all = current()
	assert(all.title == "Diagnostics: all" and #all.items == 2)
	vim.fn.maparg(" qe", "n", false, true).callback()
	local errors = current()
	assert(errors.title == "Diagnostics: errors" and #errors.items == 1 and errors.id ~= all.id)
	vim.fn.maparg(" qd", "n", false, true).callback()
	assert(current().id == all.id)
	vim.diagnostic.reset(ns)

	local actions = require("snacks.picker.config").get({ source = "grep" }).actions
	local items = {
		{ file = "one.lua", pos = { 1, 0 }, text = "one" },
		{ file = "two.lua", pos = { 2, 0 }, text = "two" },
	}
	local picker = {
		title = "Grep",
		input = {
			get = function()
				return "needle"
			end,
		},
		close = function() end,
		selected = function()
			return { items[2] }
		end,
		items = function()
			return items
		end,
	}
	actions.qflist(picker)
	assert(current().title == "Snacks: Grep — needle" and #current().items == 1)
	assert(current().items[1].text == "two")
	picker.input.get = function()
		return ""
	end
	actions.qflist_all(picker)
	assert(current().title == "Snacks: Grep" and #current().items == 2)

	require("lib.pack").load(require("plugins.copilot-chat")[1])
	local chat = require("CopilotChat").chat
	chat.bufnr = buf
	chat.get_messages = function()
		return {
			{ role = "user", content = "Question" },
			{
				role = require("CopilotChat.constants").ROLE.ASSISTANT,
				section = {
					start_line = 1,
					end_line = 2,
					blocks = {
						{ header = { filename = "example.lua", filetype = "lua" }, start_line = 1, end_line = 2 },
					},
				},
			},
		}
	end
	local mappings = require("CopilotChat").config.mappings
	mappings.quickfix_diffs.callback()
	assert(current().title == "Copilot Chat: diffs" and #current().items == 1)
	mappings.quickfix_answers.callback()
	assert(current().title == "Copilot Chat: answers" and #current().items == 1)
	assert(current().items[1].text == "Question")
end)

if not ok then
	vim.api.nvim_err_writeln(err)
	vim.cmd.cquit({ args = { "1" } })
end
print("QUICKFIX_OK")
vim.cmd("qa!")
