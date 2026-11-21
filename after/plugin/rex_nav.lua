-- <C-h/j/k/l> across Rex panes and nvim splits. Rex's init.lua passes the key
-- through while nvim is in front, and at an edge split this hands focus back
-- with init.lua's pane_focus action, which also crosses into a docked side
-- float such as the markdown preview. Sorts after herdr_nav.lua, so it wins inside Rex. Does
-- nothing outside Rex, or under tmux inside Rex, where TmuxNavigate* stays.
if not vim.env.REX_SESSION or vim.env.TMUX then
	return
end

local nav = require("mengo.rex_nav")

for key, dir in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
	local lhs = "<C-" .. key .. ">"
	vim.keymap.set("n", lhs, function()
		nav(key)
	end, { desc = "Rex/window: navigate " .. dir })
	-- Split terminals navigate too. A floating terminal (lazygit, lazydocker,
	-- floaterminal) keeps the key, since its program uses ctrl+j/k itself.
	vim.keymap.set("t", lhs, function()
		if vim.api.nvim_win_get_config(0).relative ~= "" then
			return lhs
		end
		vim.schedule(function()
			nav(key)
		end)
		return ""
	end, { expr = true, desc = "Rex/window: navigate " .. dir })
end
