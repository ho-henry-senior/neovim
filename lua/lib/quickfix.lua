local M = {}

function M.set_items(title, items, opts)
	opts = opts or {}
	items = items or {}

	if #items == 0 then
		vim.notify(opts.empty_message or "No quickfix results", vim.log.levels.INFO)
		return false
	end

	vim.fn.setqflist({}, " ", {
		title = title,
		items = items,
	})

	if opts.open ~= false then
		vim.cmd("copen")
	end

	return true
end

function M.title_new_list(title, action, ...)
	local previous_id = vim.fn.getqflist({ id = 0 }).id
	action(...)
	local id = vim.fn.getqflist({ id = 0 }).id
	if id ~= 0 and id ~= previous_id then
		vim.fn.setqflist({}, "a", { id = id, title = title })
	end
end

return M
