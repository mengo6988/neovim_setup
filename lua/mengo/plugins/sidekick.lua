-- Inside Rex, ctrl+hjkl at an edge split hands focus to the Rex pane beyond it.
-- Sidekick's own nav_* keys send the key to the CLI at an edge and never call
-- cli.win.nav there, so the keys are replaced. Elsewhere its defaults stay.
local rex_keys = {}
if vim.env.REX_SESSION and not vim.env.TMUX then
	for name, key in pairs({ nav_left = "h", nav_down = "j", nav_up = "k", nav_right = "l" }) do
		rex_keys[name] = {
			"<c-" .. key .. ">",
			function()
				require("mengo.rex_nav")(key)
			end,
			expr = false, -- the default is an expr map, which can't switch windows
		}
	end
end

return {
	{
		"folke/sidekick.nvim",
		opts = {
			nes = { enabled = false }, -- no Copilot subscription
			cli = {
				win = {
					layout = "left",
					split = { width = 90 },
					keys = rex_keys,
				},
				mux = {
					backend = "tmux",
					enabled = true, -- persist CLI sessions across restarts
				},
				picker = "snacks", -- already have snacks.nvim
			},
		},
		event = "VeryLazy",
		-- stylua: ignore
		keys = {
			-- CLI keymaps
			-- { "<C-.>",      function() require("sidekick.cli").focus() end,                                desc = "Sidekick Focus",           mode = { "n", "t", "i", "x" } },
			{ "<leader>aa", function() require("sidekick.cli").toggle() end,                               desc = "Sidekick Toggle CLI" },
			{ "<leader>as", function() require("sidekick.cli").select() end,                               desc = "Select CLI" },
			{ "<leader>ad", function() require("sidekick.cli").close() end,                                desc = "Detach a CLI Session" },
			{ "<leader>at", function() require("sidekick.cli").send({ msg = "{this}" }) end,               desc = "Send This",                mode = { "x", "n" } },
			{ "<leader>af", function() require("sidekick.cli").send({ msg = "{file}" }) end,               desc = "Send File" },
			{ "<leader>av", function() require("sidekick.cli").send({ msg = "{selection}" }) end,          desc = "Send Visual Selection",    mode = { "x" } },
			{ "<leader>ap", function() require("sidekick.cli").prompt() end,                               desc = "Sidekick Select Prompt",   mode = { "n", "x" } },
			{ "<leader>ac", function() require("sidekick.cli").toggle({ name = "claude", focus = true }) end, desc = "Sidekick Toggle Claude" },
			{ "<leader>aD", function() require("sidekick.cli").close({ kill = true }) end,                    desc = "Kill CLI Session" },
		},
	},
}
