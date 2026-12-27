local function toggle_rendering()
	local rm = require("render-markdown")
	local enabled = require("render-markdown.state").enabled
	if enabled then
		rm.disable()
	else
		rm.enable()
	end
end

return {
	{
		src = "https://github.com/MeanderingProgrammer/render-markdown.nvim",
		name = "render-markdown.nvim",
		ft = "markdown",
		module = "render-markdown",
		opts = require("plugins.markdown.render_opts"),
		keys = {
			{
				lhs = "<leader>mt",
				desc = "Markdown rendering toggle",
				callback = toggle_rendering,
			},
		},
	},
}
