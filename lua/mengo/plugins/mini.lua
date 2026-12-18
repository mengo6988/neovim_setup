return {
	{
		"echasnovski/mini.nvim",
		-- eager: mini.icons is used by eager plugins at startup
		-- Full nvim-treesitter-textobjects spec (branch, setup(), move motions)
		-- lives in treesitter.lua; mini.ai only needs its query files on rtp.
		dependencies = { "nvim-treesitter/nvim-treesitter-textobjects" },
		version = false,
		config = function()
			-- render-markdown's mini icon provider checks _G.MiniIcons; without this
			-- setup call it silently fell back to devicons/no icons
			require("mini.icons").setup()
			-- replaces bufferline.nvim, which calls vim.F.if_nil (removed in Nvim 0.15) and is unmaintained
			require("mini.tabline").setup()
			require("mini.surround").setup({
				highlight_duration = 500,
				mappings = {
					add = "ys",
					delete = "ds",
					find = "",
					find_left = "",
					highlight = "",
					replace = "cs",
					update_n_lines = "",

					-- Add this only if you don't want to use extended mappings
					suffix_last = "",
					suffix_next = "",
				},
				search_method = "cover_or_next",
			})
			-- surround is only used from Normal mode; the Visual `ys` made every visual `y` wait out timeoutlen
			vim.keymap.del("x", "ys")
			local spec_treesitter = require("mini.ai").gen_spec.treesitter
			require("mini.ai").setup({
				n_lines = 500,
				custom_textobjects = {
					a = spec_treesitter({ a = "@parameter.outer", i = "@parameter.inner" }),
					c = spec_treesitter({ a = "@class.outer", i = "@class.inner" }),
					f = spec_treesitter({ a = "@function.outer", i = "@function.inner" }),
					F = spec_treesitter({ a = "@call.outer", i = "@call.inner" }),
					i = spec_treesitter({
						a = { "@conditional.outer", "@loop.outer" },
						i = { "@conditional.inner", "@loop.inner" },
					}),
					-- o, not l: mini.ai owns al/il as "around/inside last"
					o = spec_treesitter({
						a = { "@block.outer", "@conditional.outer", "@loop.outer" },
						i = { "@block.inner", "@conditional.inner", "@loop.inner" },
					}),
				},
			})
			require("mini.pairs").setup({})
			-- quickfix suffix off: mini.bracketed loads after remap.lua and would
			-- overwrite its centring ]q/[q maps. comment off: ]c/[c stay the builtin diff-change jump.
			require("mini.bracketed").setup({ quickfix = { suffix = "" }, comment = { suffix = "" } })
			-- gx exchange, gs sort, g= evaluate, gm multiply.
			-- replace disabled: gr belongs to LSP references; builtin visual `P` pastes without yanking.
			-- builtin gx (open URL) is remapped to gX in remap.lua.
			require("mini.operators").setup({
				replace = { prefix = "" },
			})
		end,
	},
}
