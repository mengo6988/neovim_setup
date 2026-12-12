local set = vim.opt_local
set.wrap = true
set.linebreak = true
-- spell off by default. Enable per-buffer with :setlocal spell when proofreading prose.
vim.keymap.set("n", "<leader>cc", function()
	local line = vim.api.nvim_get_current_line()

	if line:match("%[ %]") then
		line = line:gsub("%[ %]", "[x]", 1)
	elseif line:match("%[x%]") then
		line = line:gsub("%[x%]", "[ ]", 1)
	else
		return
	end

	vim.api.nvim_set_current_line(line)
end, { buffer = true, desc = "Toggle markdown checkbox" })

vim.keymap.set("x", "<leader>cc", function()
	-- '< and '> hold the previous selection until Visual mode ends, so read the live one
	local a, b = vim.fn.line("v"), vim.fn.line(".")

	for i = math.min(a, b), math.max(a, b) do
		local line = vim.fn.getline(i)

		if line:match("%[ %]") then
			line = line:gsub("%[ %]", "[x]", 1)
		elseif line:match("%[x%]") then
			line = line:gsub("%[x%]", "[ ]", 1)
		end

		vim.fn.setline(i, line)
	end
	vim.cmd("normal! \27")
end, { buffer = true, desc = "Toggle markdown checkboxes (visual)" })

vim.keymap.set("n", "<leader>oc", "o- [ ] ", { buffer = true, desc = "Insert checkbox in new row" })
vim.keymap.set("n", "<leader>ic", "I- [ ] <Esc>", { buffer = true, desc = "Insert checkbox in new row" })
