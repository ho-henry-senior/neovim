# Validate config by loading full plugins in headless mode
check:
	#!/usr/bin/env bash
	set -euo pipefail
	echo "Validating Neovim config (including plugins)..."
	OUTPUT=$(nvim --headless -c "lua vim.print('NVIM_CONFIG_OK')" -c "quitall!" 2>&1)
	if echo "$OUTPUT" | grep -q "NVIM_CONFIG_OK"; then
		echo "✓ Config and plugins are valid"
	else
		echo "✗ Config validation did not complete:"
		echo "$OUTPUT"
		exit 1
	fi

doctor:
	#!/usr/bin/env bash
	set -euo pipefail

	missing_required=0

	check_tool() {
		local name="$1"
		local required="${2:-required}"

		if command -v "$name" >/dev/null 2>&1; then
			printf "  ✓ %s\n" "$name"
		elif [[ "$required" == "required" ]]; then
			printf "  ✗ %s\n" "$name"
			missing_required=1
		else
			printf "  ! %s\n" "$name"
		fi
	}

	check_file() {
		local label="$1"
		local path="$2"
		local required="${3:-required}"

		if [[ -x "$path" ]]; then
			printf "  ✓ %s\n" "$label"
		elif [[ "$required" == "required" ]]; then
			printf "  ✗ %s\n" "$label"
			missing_required=1
		else
			printf "  ! %s\n" "$label"
		fi
	}

	check_tool_or_file() {
		local name="$1"
		local path="$2"
		local required="${3:-required}"

		if command -v "$name" >/dev/null 2>&1 || [[ -x "$path" ]]; then
			printf "  ✓ %s\n" "$name"
		elif [[ "$required" == "required" ]]; then
			printf "  ✗ %s\n" "$name"
			missing_required=1
		else
			printf "  ! %s\n" "$name"
		fi
	}

	echo "Core"
	check_tool nvim
	check_tool rg
	check_tool fd
	check_tool tree-sitter
	check_tool stylua
	check_tool node
	check_tool python

	echo
	echo "Language servers and formatters"
	check_tool lua-language-server
	check_tool bash-language-server
	check_tool vscode-css-language-server
	check_tool vscode-html-language-server
	check_tool vscode-json-language-server
	check_tool tsc
	check_tool yaml-language-server
	check_tool pyright-langserver
	check_tool ruff
	check_tool marksman
	check_tool prettier
	check_tool_or_file roslyn-language-server "$HOME/.dotnet/tools/roslyn-language-server" optional
	check_tool_or_file csharpier "$HOME/.dotnet/tools/csharpier" optional

	echo
	echo "Optional workflows"
	check_tool lazygit optional
	check_tool terraform-ls optional
	check_tool terraform optional
	check_tool dotnet optional
	check_tool vscode-eslint-language-server optional

	if [[ -f package.json ]]; then
		echo
		echo "Project-local Node tools"
		check_file eslint node_modules/.bin/eslint optional
		check_file jest node_modules/.bin/jest optional
		check_file mocha node_modules/.bin/mocha optional
	fi

	if [[ "$missing_required" -ne 0 ]]; then
		echo
		echo "Missing required tools"
		exit 1
	fi

	echo
	echo "Required tools available"

profile:
	#!/usr/bin/env bash
	set -euo pipefail
	PROFILE_DIR="${TMPDIR:-/tmp}/nvim-profile"
	PROFILE="$PROFILE_DIR/startuptime.log"
	mkdir -p "$PROFILE_DIR/state"
	: > "$PROFILE"
	export NVIM_LOG_FILE="$PROFILE_DIR/nvim.log"
	export XDG_STATE_HOME="$PROFILE_DIR/state"
	echo "Writing Neovim startup profile to $PROFILE..."
	nvim --headless --startuptime "$PROFILE" --cmd "set shadafile=NONE" -c "quitall!"
	echo "✓ Startup profile written"

lazy-check:
	#!/usr/bin/env bash
	set -euo pipefail

	TEST_DIR="${TMPDIR:-/tmp}/nvim-lazy-check"
	mkdir -p "$TEST_DIR/state"

	run_nvim() {
		NVIM_LOG_FILE="$TEST_DIR/nvim.log" \
		XDG_STATE_HOME="$TEST_DIR/state" \
		nvim --headless --cmd "set shadafile=NONE" "$@"
	}

	assert_output() {
		local label="$1"
		local expected="$2"
		shift 2
		local output

		output="$(run_nvim "$@" 2>&1)"
		if [[ "$output" == *"$expected"* ]]; then
			printf "  ✓ %s\n" "$label"
		else
			printf "  ✗ %s\n" "$label"
			printf "Expected output containing: %s\n" "$expected"
			printf "Actual output:\n%s\n" "$output"
			exit 1
		fi
	}

	LUA_FILE="$TEST_DIR/lazy-check.lua"
	printf 'local value={a=1,b=2}\n' > "$LUA_FILE"

	echo "Checking lazy-loading lifecycle assumptions..."
	assert_output "conform stays unloaded on empty startup" "false" \
		-c "lua vim.print(package.loaded['conform'] ~= nil)" \
		-c "quitall!"
	assert_output "gitsigns setup is active on empty startup" "true" \
		-c "lua vim.print(require('gitsigns.config').config.current_line_blame)" \
		-c "quitall!"
	assert_output "marks are shown and navigable" "MARKS_OK" \
		-c "lua local b = vim.api.nvim_get_current_buf(); vim.api.nvim_buf_set_lines(b, 0, -1, false, {'one', 'two'}); vim.cmd('normal! ma'); assert(vim.wo.signcolumn == 'auto:1-2'); assert(vim.fn.maparg('m]', 'n') ~= '' and vim.fn.maparg('m[', 'n') ~= ''); assert(vim.wait(1000, function() return #vim.fn.sign_getplaced(b, {group = 'MarkSigns'})[1].signs == 1 end)); print('MARKS_OK')" \
		-c "quitall!"
	assert_output "parser updates run only for nvim-treesitter updates" "TREESITTER_PACK_UPDATE_OK" \
		-c "lua local count = 0; vim.api.nvim_create_user_command('TSUpdate', function() count = count + 1 end, {force = true}); local function emit(kind, name) vim.api.nvim_exec_autocmds('PackChanged', {data = {kind = kind, spec = {name = name}}}) end; emit('update', 'snacks.nvim'); emit('install', 'nvim-treesitter'); assert(count == 0); emit('update', 'nvim-treesitter'); assert(count == 1); print('TREESITTER_PACK_UPDATE_OK')" \
		-c "quitall!"
	assert_output "opening a Lua file loads conform" "true" \
		"$LUA_FILE" \
		-c "lua vim.print(package.loaded['conform'] ~= nil)" \
		-c "quitall!"
	assert_output "opening a Lua file sets up gitsigns" "true" \
		"$LUA_FILE" \
		-c "lua vim.print(require('gitsigns.config').config.current_line_blame)" \
		-c "quitall!"
	assert_output "SessionLoadPost loads conform" "true" \
		-c "doautocmd SessionLoadPost" \
		-c "lua vim.print(package.loaded['conform'] ~= nil)" \
		-c "quitall!"
	assert_output "LogMessages appends message history" "MESSAGE_LOG_OK" \
		-c "lua vim.cmd(\"echomsg 'MESSAGE_LOG_TEST'\")" \
		-c "LogMessages" \
		-c "lua local path = vim.fs.joinpath(vim.fn.stdpath('state'), 'messages.log'); local content = table.concat(vim.fn.readfile(path), '\\n'); assert(content:find('MESSAGE_LOG_TEST', 1, true)); print('MESSAGE_LOG_OK')" \
		-c "quitall!"
	assert_output "Copilot CLI key opens a vertical terminal" "COPILOT_CLI_KEY_OK" \
		-c "lua local map = vim.fn.maparg('<leader>ac', 'n'); assert(map:match('vert ter copilot')); assert(vim.fn.maparg('<leader>aC', 'n') == ''); print('COPILOT_CLI_KEY_OK')" \
		-c "quitall!"
	assert_output "WhichKey lists file finder after file explorer" "WHICH_KEY_ORDER_OK" \
		-c "lua vim.defer_fn(function() local ok, err = pcall(function() local mode = require('which-key.buf').get({mode = 'n'}); local parent = assert(mode.tree:find('<leader>')); local view = require('which-key.view'); local items = {}; for _, node in ipairs(parent:children()) do table.insert(items, view.item(node, {parent = parent})) end; view.sort(items); local pos = {}; for i, item in ipairs(items) do pos[item.desc] = i end; assert(pos['File explorer'] and pos['File finder'] == pos['File explorer'] + 1); print('WHICH_KEY_ORDER_OK') end); if not ok then print(err); vim.cmd('cquit') else vim.cmd('quitall!') end end, 100)"
	assert_output "WhichKey groups 99 AI actions" "WHICH_KEY_99_ORDER_OK" \
		-c "lua vim.defer_fn(function() local ok, err = pcall(function() local mode = require('which-key.buf').get({mode = 'n'}); local parent = assert(mode.tree:find('<leader>a')); local view = require('which-key.view'); local items = {}; for _, node in ipairs(parent:children()) do table.insert(items, view.item(node, {parent = parent})) end; view.sort(items); local count, first, last = 0; for i, item in ipairs(items) do if item.desc:match('^99 ') then count = count + 1; first = first or i; last = i end end; assert(count == 4 and last - first + 1 == count, vim.inspect(items)); print('WHICH_KEY_99_ORDER_OK') end); if not ok then print(err); vim.cmd('cquit') else vim.cmd('quitall!') end end, 100)"
	assert_output "Lualine shows macro recording" "LUALINE_RECORDING_OK" \
		-c "luafile tests/lualine-recording.lua"
	assert_output "99 stays unloaded until requested" "99_LAZY_OK" \
		-c "lua assert(package.loaded['99'] == nil); assert(vim.fn.maparg('<leader>av', 'v') ~= ''); for _, lhs in ipairs({'<leader>ag', '<leader>ai', '<leader>ao', '<leader>ax'}) do assert(vim.fn.maparg(lhs, 'n') ~= '') end; for _, lhs in ipairs({'<leader>9v', '<leader>9s', '<leader>9c', '<leader>9o', '<leader>9x'}) do assert(vim.fn.maparg(lhs, 'n') == '' and vim.fn.maparg(lhs, 'v') == '') end; print('99_LAZY_OK')" \
		-c "quitall!"
	assert_output "99 loads the Copilot provider with unattended permissions" "99_PROVIDER_OK" \
		-c "lua local spec = require('plugins.99')[1]; require('lib.pack').load(spec); local p = require('99').get_provider(); assert(p == require('99').Providers.CopilotProvider); assert(require('99').get_model() == 'auto'); local cmd = p:_build_command('test prompt', {model = 'auto', tmp_file = '/tmp/99-test/result'}); assert(vim.deep_equal(cmd, {'env', 'COPILOT_HOME=' .. vim.fs.joinpath(vim.fn.stdpath('state'), '99-copilot'), 'copilot', '--sync-session=off', '--model', 'auto', '--allow-all-tools', '--add-dir', '/tmp/99-test', '--prompt', 'test prompt'})); print('99_PROVIDER_OK')" \
		-c "quitall!"
	assert_output "99 provider retrieves the response file" "99_RESPONSE_OK" \
		-c "lua require('lib.pack').load(require('plugins.99')[1]); local p = require('99').get_provider(); local path = vim.fn.tempname(); local logger = {set_area = function(self) return self end, debug = function() end, fatal = function() end}; local context = {model = 'auto', tmp_file = path, logger = logger, is_cancelled = function() return false end, _set_process = function(self, proc) self.proc = proc end}; local result; vim.system = function(cmd, opts, callback) assert(cmd[1] == 'env' and cmd[3] == 'copilot'); vim.schedule(function() vim.fn.writefile({'replacement'}, path); callback({code = 0}) end); return {kill = function() end} end; p:make_request('test', context, {on_start = function() end, on_stdout = function() end, on_stderr = function() end, on_complete = function(status, text) result = {status, text} end}); assert(vim.wait(1000, function() return result ~= nil end)); assert(vim.deep_equal(result, {'success', 'replacement'})); assert(context.proc); vim.fn.delete(path); print('99_RESPONSE_OK')" \
		-c "quitall!"
	assert_output "Copilot explain key opens chat from visual selection" "COPILOT_CHAT_VISUAL_OK" \
		-c "lua vim.api.nvim_buf_set_lines(0, 0, -1, false, {'first line', 'second line'}); local source = vim.api.nvim_get_current_buf(); vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes('Vj<leader>aa', true, false, true), 'xt', false); local chat = require('CopilotChat'); assert(chat.chat:visible()); local selection = require('CopilotChat.select').get(source); assert(selection and selection.content == 'first line\nsecond line'); print('COPILOT_CHAT_VISUAL_OK')" \
		-c "quitall!"
	assert_output "TypeScript server resolves JavaScript navigation" "TS_LSP_OK" \
		-c "lua vim.api.nvim_buf_set_name(0, vim.fn.getcwd() .. '/ts-lsp-check.js'); vim.api.nvim_buf_set_lines(0, 0, -1, false, {'const target = 42;', 'console.log(target);'}); vim.bo.filetype = 'javascript'; assert(vim.wait(5000, function() return #vim.lsp.get_clients({bufnr = 0, name = 'ts_ls'}) > 0 end)); local client = vim.lsp.get_clients({bufnr = 0, name = 'ts_ls'})[1]; local params = {textDocument = vim.lsp.util.make_text_document_params(), position = {line = 1, character = 13}}; local definition = client:request_sync('textDocument/definition', params, 5000, 0); assert(definition and definition.result and #definition.result > 0); params.context = {includeDeclaration = true}; local refs = client:request_sync('textDocument/references', params, 5000, 0); assert(refs and refs.result and #refs.result == 2); print('TS_LSP_OK')" \
		-c "quitall!"
	assert_output "native LSP and buffer completion" "NATIVE_COMPLETION_OK" \
		"$TEST_DIR/completion-check.js" \
		-c "luafile tests/completion.lua"
	echo "✓ Lazy-loading checks passed"

fmt:
	@echo "Formatting Lua files..."
	@stylua .
	@echo "✓ Formatting complete"

fmt-check:
	@echo "Checking code formatting..."
	@stylua --check .
	@echo "✓ Formatting valid!"

quickfix-check:
	nvim --headless --cmd "set shadafile=NONE" -c "luafile tests/quickfix.lua"

validate: check lazy-check quickfix-check fmt-check
