local function check(fn)
	local ok, err = pcall(fn)
	if not ok then
		vim.api.nvim_err_writeln(err)
		vim.cmd.cquit({ args = { "1" } })
	end
end

local function wait_for(predicate, callback)
	local deadline = vim.uv.hrtime() + 10 * 1e9
	local function poll()
		check(function()
			local result = predicate()
			if result then
				callback(result)
			elseif vim.uv.hrtime() >= deadline then
				error("Timed out waiting for completion")
			else
				vim.defer_fn(poll, 50)
			end
		end)
	end
	vim.defer_fn(poll, 50)
end

local function accept(word, is_lsp, callback)
	wait_for(function()
		local info = vim.fn.complete_info({ "items", "selected" })
		if vim.fn.pumvisible() ~= 1 then
			return
		end
		for index, item in ipairs(info.items) do
			if item.word == word and (not is_lsp or (item.user_data and item.user_data.nvim)) then
				assert(info.selected == -1, "Completion should not be preselected")
				return index
			end
		end
	end, function(index)
		vim.api.nvim_input(string.rep("<C-n>", index) .. "<C-y>")
		vim.defer_fn(function()
			check(callback)
		end, 200)
	end)
end

vim.api.nvim_buf_set_lines(0, 0, -1, false, { "console." })
vim.bo.filetype = "javascript"
assert(
	vim.wait(10000, function()
		local clients = vim.lsp.get_clients({ bufnr = 0, name = "ts_ls" })
		return clients[1] and clients[1].initialized
	end),
	"TypeScript server did not attach"
)

vim.defer_fn(function()
	check(function()
		vim.api.nvim_input("Alo")
		accept("log", true, function()
			assert(vim.api.nvim_get_current_line() == "console.log")
			vim.api.nvim_input("<Esc>")
			vim.defer_fn(function()
				check(function()
					vim.cmd("enew!")
					vim.api.nvim_buf_set_lines(0, 0, -1, false, { "uniqueBufferOnlyWord", "" })
					vim.api.nvim_win_set_cursor(0, { 2, 0 })
					vim.api.nvim_input("iuniqueBufferOnly")
					accept("uniqueBufferOnlyWord", false, function()
						assert(vim.api.nvim_get_current_line() == "uniqueBufferOnlyWord")
						vim.api.nvim_input("<Esc>")
						vim.defer_fn(function()
							check(function()
								require("snacks").picker.files()
								wait_for(function()
									return vim.bo.filetype == "snacks_picker_input"
								end, function()
									assert(vim.bo.autocomplete == false, "Completion is enabled in picker input")
									print("NATIVE_COMPLETION_OK")
									vim.cmd("qa!")
								end)
							end)
						end, 100)
					end)
				end)
			end, 100)
		end)
	end)
end, 100)
