-- Move one nvim window in a direction, or hand focus to Rex at an edge split
-- with init.lua's pane_focus action. Callers check they are inside Rex first:
-- after/plugin/rex_nav.lua and the sidekick keys in plugins/sidekick.lua.
local DIRS = { h = "left", j = "down", k = "up", l = "right" }
local has_rex = vim.fn.executable("rex") == 1 -- vim.system throws on a missing binary

---@param key "h"|"j"|"k"|"l"
return function(key)
	local win = vim.api.nvim_get_current_win()
	vim.cmd.wincmd(key)
	if has_rex and vim.api.nvim_get_current_win() == win then
		-- --autostart=false: a keypress must never start a Rex server. No -s: rex finds
		-- the session from REX_BLOCK, since Rex Server preview.23 stopped setting REX_SESSION.
		vim.system(
			{ "rex", "--autostart=false", "do", "pane_focus", "direction=" .. DIRS[key] },
			{ timeout = 2000 }
		)
	end
end
