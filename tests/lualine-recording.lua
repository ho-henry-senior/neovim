local function statusline()
	return vim.api.nvim_eval_statusline(vim.o.statusline, { maxwidth = 200 }).str
end

local function finish(ok, err)
	if not ok then
		vim.api.nvim_err_writeln(err)
		vim.cmd("cquit")
	else
		print("LUALINE_RECORDING_OK")
		vim.cmd("quitall!")
	end
end

vim.defer_fn(function()
	local ok, err = pcall(function()
		assert(not statusline():find("REC @", 1, true))
		vim.api.nvim_input("qz")
	end)
	if not ok then
		return finish(false, err)
	end

	vim.defer_fn(function()
		local recording_ok, recording_err = pcall(function()
			assert(vim.fn.reg_recording() == "z")
			assert(statusline():find("REC @z", 1, true), statusline())
			vim.api.nvim_input("q")
		end)
		if not recording_ok then
			return finish(false, recording_err)
		end

		vim.defer_fn(function()
			finish(pcall(function()
				assert(vim.fn.reg_recording() == "")
				assert(not statusline():find("REC @", 1, true))
			end))
		end, 200)
	end, 200)
end, 200)
