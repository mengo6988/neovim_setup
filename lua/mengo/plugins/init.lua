return {
	{
		"folke/snacks.nvim",
		-- dashboard must draw on the startup buffer, and Snacks.* is a global other specs call
		lazy = false,
		priority = 1000,
		opts = {
			lazygit = { enabled = true },
			bufdelete = { enabled = true },
			-- minified bundles / huge JSON get a plain `bigfile` filetype before LSP, treesitter etc. attach
			bigfile = { enabled = true },
			-- highlight LSP references to the symbol under the cursor; ]r / [r jump between them
			words = { enabled = true },
			indent = { enabled = true, animate = { enabled = false } },
			notifier = { enabled = true },
			zen = { enabled = true },
			dashboard = {
				enabled = true,
				preset = {
					header = [[
   ███╗   ███╗███████╗███╗   ██╗ ██████╗  ██████╗
   ████╗ ████║██╔════╝████╗  ██║██╔════╝ ██╔═══██╗
   ██╔████╔██║█████╗  ██╔██╗ ██║██║  ███╗██║   ██║
   ██║╚██╔╝██║██╔══╝  ██║╚██╗██║██║   ██║██║   ██║
   ██║ ╚═╝ ██║███████╗██║ ╚████║╚██████╔╝╚██████╔╝
   ╚═╝     ╚═╝╚══════╝╚═╝  ╚═══╝ ╚═════╝  ╚═════╝
					]],
					keys = {
						{ icon = " ", key = "f", desc = "Find File", action = ":Telescope find_files" },
						{ icon = " ", key = "n", desc = "New File", action = ":ene | startinsert" },
						{ icon = " ", key = "g", desc = "Grep Text", action = ":Telescope live_grep" },
						{ icon = " ", key = "r", desc = "Recent Files", action = ":Telescope oldfiles" },
						{ icon = " ", key = "p", desc = "Projects", action = ":NeovimProjectDiscover" },
						{ icon = " ", key = "c", desc = "Config", action = ":edit ~/.config/nvim/init.lua" },
						{ icon = "󰒲 ", key = "L", desc = "Lazy", action = ":Lazy" },
						{ icon = " ", key = "q", desc = "Quit", action = ":qa" },
					},
				},
				sections = {
					{ section = "header" },
					{ section = "keys", gap = 1, padding = 1 },
					{ section = "startup" },
				},
			},
		},
		keys = {
			{
				"]r",
				function()
					Snacks.words.jump(vim.v.count1)
				end,
				desc = "Next reference",
			},
			{
				"[r",
				function()
					Snacks.words.jump(-vim.v.count1)
				end,
				desc = "Prev reference",
			},
			{
				"<leader>gb",
				function()
					Snacks.picker.git_branches()
				end,
				desc = "Git Branches",
			},
			{
				"<leader>gl",
				function()
					Snacks.picker.git_log()
				end,
				desc = "Git Log",
			},
			{
				"<leader>gL",
				function()
					Snacks.picker.git_log_line()
				end,
				desc = "Git Log Line",
			},
			{
				"<leader>gs",
				function()
					Snacks.picker.git_status()
				end,
				desc = "Git Status",
			},
			{
				"<leader>gS",
				function()
					Snacks.picker.git_stash()
				end,
				desc = "Git Stash",
			},
			{
				"<leader>gd",
				function()
					Snacks.picker.git_diff()
				end,
				desc = "Git Diff (Hunks)",
			},
			{
				"<leader>gf",
				function()
					Snacks.picker.git_log_file()
				end,
				desc = "Git Log File",
			},
			{
				"<leader>lg",
				function()
					Snacks.lazygit()
				end,
				desc = "Lazygit",
			},
			{
				"<leader>ld",
				function()
					Snacks.terminal("lazydocker", { win = { style = "lazygit" } })
				end,
				desc = "Lazydocker",
			},
			{
				"<leader>ls",
				function()
					Snacks.terminal("lazysql", { win = { style = "lazygit" } })
				end,
				desc = "Lazysql",
			},
		},
	},
	{
		"nvim-lua/plenary.nvim",
		lazy = true,
	},
	{
		"lewis6991/gitsigns.nvim",
		event = { "BufReadPre", "BufNewFile" },
		keys = {
			{ "<leader>gD", "<cmd>Gitsigns diff<CR>", desc = "[G]it [D]iff panel" },
		},
		opts = {
			on_attach = function(bufnr)
				local gs = require("gitsigns")
				local function map(mode, lhs, rhs, desc)
					vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
				end

				-- Navigation
				map("n", "]h", function()
					if vim.wo.diff then
						vim.cmd.normal({ "]c", bang = true })
					else
						gs.nav_hunk("next")
					end
				end, "Next hunk")
				map("n", "[h", function()
					if vim.wo.diff then
						vim.cmd.normal({ "[c", bang = true })
					else
						gs.nav_hunk("prev")
					end
				end, "Prev hunk")

				-- Actions
				map("n", "<leader>ghs", gs.stage_hunk, "[G]it [H]unk [S]tage (again to unstage)")
				map("n", "<leader>ghr", gs.reset_hunk, "[G]it [H]unk [R]eset")
				map("x", "<leader>ghs", function()
					gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
				end, "[G]it [H]unk [S]tage selection")
				map("x", "<leader>ghr", function()
					gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
				end, "[G]it [H]unk [R]eset selection")
				map("n", "<leader>ghp", gs.preview_hunk, "[G]it [H]unk [P]review")
				map("n", "<leader>ghB", gs.toggle_current_line_blame, "[G]it inline [B]lame toggle")
				-- Reviewing an agent's edits: ]q through every hunk, stage what stays, reset what goes
				map("n", "<leader>ghq", function()
					gs.setqflist("all")
				end, "[G]it [H]unks of every changed file to [Q]uickfix")
				map("n", "<leader>ghw", function()
					gs.toggle_linehl()
					gs.toggle_word_diff()
				end, "[G]it [H]unk inline [W]ord diff toggle")
			end,
		},
	},
	{
		"stevearc/conform.nvim",
		event = "BufWritePre",
		-- <leader>f / <leader>W live in remap.lua and reach conform through :Format and :w,
		-- so no `keys` here: a lazy keys stub would replace those maps and leave nothing behind
		cmd = { "Format", "FormatDisable", "FormatEnable" },
		config = function()
			require("conform").setup({
				formatters_by_ft = {
					lua = { "stylua" },
					python = function(bufnr)
						if require("conform").get_formatter_info("ruff_format", bufnr).available then
							return { "ruff_format" }
						else
							return { "isort", "black" }
						end
					end,
					-- oxfmt only runs under its own config (see formatters.oxfmt), else prettier gets its turn
					javascript = { "oxfmt", "prettier", stop_after_first = true },
					typescript = { "oxfmt", "prettier", stop_after_first = true },
					typescriptreact = { "oxfmt", "prettier", stop_after_first = true },
					javascriptreact = { "oxfmt", "prettier", stop_after_first = true },
					rust = { "rustfmt" },
					cpp = { "clang-format" },
					c = { "clang-format" },
					java = { "clang-format" },
					css = { "prettier" },
					scss = { "prettier" },
					json = { "prettier" },
					markdown = { "prettier" },
				},
				formatters = {
					-- conform's default oxfmt roots include vite.config.*, which prettier repos have too
					oxfmt = {
						cwd = require("conform.util").root_file({
							".oxfmtrc.json",
							".oxfmtrc.jsonc",
							"oxfmt.config.ts",
							"oxfmt.config.mts",
						}),
						require_cwd = true,
					},
					-- Only format with prettier if the project opted into it; otherwise
					-- fall through to lsp_format (see format_on_save below) instead of
					-- imposing prettier's defaults on repos that never asked for it.
					prettier = {
						condition = function(_, ctx)
							local config = vim.fs.find({
								".prettierrc",
								".prettierrc.json",
								".prettierrc.yml",
								".prettierrc.yaml",
								".prettierrc.json5",
								".prettierrc.js",
								".prettierrc.cjs",
								".prettierrc.mjs",
								".prettierrc.toml",
								"prettier.config.js",
								"prettier.config.cjs",
								"prettier.config.mjs",
							}, { path = ctx.filename, upward = true, stop = vim.uv.os_homedir() })[1]
							if config then
								return true
							end

							local pkg_json = vim.fs.find("package.json", {
								path = ctx.filename,
								upward = true,
								stop = vim.uv.os_homedir(),
							})[1]
							if not pkg_json then
								return false
							end
							local ok, data = pcall(vim.json.decode, table.concat(vim.fn.readfile(pkg_json), "\n"))
							return ok and data.prettier ~= nil
						end,
					},
				},
				format_on_save = function(bufnr)
					-- Disable with a global or buffer-local variable
					if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
						return
					end
					-- 500 ms cut off prettier on large files under load, saving them unformatted
					return { timeout_ms = 2000, lsp_format = "fallback" }
				end,
			})

			vim.api.nvim_create_user_command("FormatDisable", function(args)
				if args.bang then
					-- FormatDisable! will disable formatting just for this buffer
					vim.b.disable_autoformat = true
				else
					vim.g.disable_autoformat = true
				end
			end, {
				desc = "Disable autoformat-on-save",
				bang = true,
			})

			vim.api.nvim_create_user_command("FormatEnable", function()
				vim.b.disable_autoformat = false
				vim.g.disable_autoformat = false
			end, {
				desc = "Re-enable autoformat-on-save",
			})

			vim.api.nvim_create_user_command("Format", function(args)
				local range = nil
				if args.count ~= -1 then
					local end_line = vim.api.nvim_buf_get_lines(0, args.line2 - 1, args.line2, true)[1]
					range = {
						start = { args.line1, 0 },
						["end"] = { args.line2, end_line:len() },
					}
				end
				require("conform").format({ async = true, lsp_format = "fallback", range = range })
			end, { range = true })
		end,
	},
	{ "HiPhish/rainbow-delimiters.nvim", event = { "BufReadPost", "BufNewFile" } },
	{
		"nvim-lualine/lualine.nvim",
		-- statusline: must exist before first redraw
		dependencies = {
			"nvim-tree/nvim-web-devicons",
			"catppuccin",
		},
		opts = {
			options = {
				theme = "catppuccin-nvim",
				icons_enabled = true,
				component_separators = { left = "", right = "" },
				section_separators = { left = "", right = "" },
				disabled_filetypes = {
					statusline = {},
					winbar = {},
				},
				ignore_focus = {},
				always_divide_middle = true,
				globalstatus = true,
				refresh = {
					statusline = 1000,
					tabline = 1000,
					winbar = 1000,
				},
			},
			sections = {
				lualine_a = {
					"mode",
					{
						-- Add recording status display
						function()
							local recording_register = vim.fn.reg_recording()
							if recording_register ~= "" then
								return "Recording @" .. recording_register
							end
							return ""
						end,
						-- color = { fg = "#ff6077" } -- Red highlight for recording
					},
				},
				lualine_b = { "branch", "diff", "diagnostics" },
				lualine_c = { { "filename", file_status = true, path = 1 } },
				lualine_x = { "encoding", "fileformat", "filetype" },
				lualine_y = { "searchcount", "selectioncount", "progress" },
				lualine_z = { "location" },
			},
			inactive_sections = {
				lualine_a = {},
				lualine_b = {},
				lualine_c = { "filename" },
				lualine_x = { "location" },
				lualine_y = {},
				lualine_z = {},
			},
			tabline = {},
			winbar = {},
			inactive_winbar = {},
			extensions = {},
		},
		-- config = function()
		--   require('lualine').setup({
		--
		--   })
		-- end
	},
	{
		"christoomey/vim-tmux-navigator",
		cmd = {
			"TmuxNavigateLeft",
			"TmuxNavigateDown",
			"TmuxNavigateUp",
			"TmuxNavigateRight",
			"TmuxNavigatePrevious",
		},
		keys = {
			{ "<C-h>", "<cmd><C-U>TmuxNavigateLeft<cr>", desc = "Tmux/window: navigate left" },
			{ "<C-j>", "<cmd><C-U>TmuxNavigateDown<cr>", desc = "Tmux/window: navigate down" },
			{ "<C-k>", "<cmd><C-U>TmuxNavigateUp<cr>", desc = "Tmux/window: navigate up" },
			{ "<C-l>", "<cmd><C-U>TmuxNavigateRight<cr>", desc = "Tmux/window: navigate right" },
			{ "<c-\\>", "<cmd><C-U>TmuxNavigatePrevious<cr>", desc = "Tmux/window: navigate to previous" },
		},
	},
	{
		"folke/flash.nvim",
		event = "VeryLazy",
		---@type Flash.Config
		opts = {},
    -- stylua: ignore
    keys = {
      { "s",     mode = { "n", "x", "o" }, function() require("flash").jump() end,              desc = "Flash" },
      { "S",     mode = { "n", "x", "o" }, function() require("flash").treesitter() end,        desc = "Flash Treesitter" },
      { "r",     mode = "o",               function() require("flash").remote() end,            desc = "Remote Flash" },
      { "R",     mode = { "o", "x" },      function() require("flash").treesitter_search() end, desc = "Treesitter Search" },
      { "<c-s>", mode = { "c" },           function() require("flash").toggle() end,            desc = "Toggle Flash Search" },
    },
	},
	{
		"folke/todo-comments.nvim",
		event = { "BufReadPost", "BufNewFile" },
		dependencies = { "nvim-lua/plenary.nvim" },
		opts = {
			-- your configuration comes here
			-- or leave it empty to use the default settings
			-- refer to the configuration section below
			signs = true, -- show icons in the signs column
			sign_priority = 8, -- sign priority
			-- keywords recognized as todo comments
			keywords = {
				FIX = {
					icon = " ", -- icon used for the sign, and in search results
					color = "error", -- can be a hex color, or a named color (see below)
					alt = { "FIXME", "BUG", "FIXIT", "ISSUE" }, -- a set of other keywords that all map to this FIX keywords
					-- signs = false, -- configure signs for some keywords individually
				},
				TODO = { icon = " ", color = "info" },
				HACK = { icon = " ", color = "warning" },
				WARN = { icon = " ", color = "warning", alt = { "WARNING", "XXX" } },
				PERF = { icon = " ", alt = { "OPTIM", "PERFORMANCE", "OPTIMIZE" } },
				NOTE = { icon = " ", color = "hint", alt = { "INFO" } },
				TEST = { icon = "⏲ ", color = "test", alt = { "TESTING", "PASSED", "FAILED" } },
			},
			gui_style = {
				fg = "NONE", -- The gui style to use for the fg highlight group.
				bg = "BOLD", -- The gui style to use for the bg highlight group.
			},
			merge_keywords = true, -- when true, custom keywords will be merged with the defaults
			-- highlighting of the line containing the todo comment
			-- * before: highlights before the keyword (typically comment characters)
			-- * keyword: highlights of the keyword
			-- * after: highlights after the keyword (todo text)
			highlight = {
				multiline = true, -- enable multine todo comments
				multiline_pattern = "^.", -- lua pattern to match the next multiline from the start of the matched keyword
				multiline_context = 10, -- extra lines that will be re-evaluated when changing a line
				before = "", -- "fg" or "bg" or empty
				keyword = "wide", -- "fg", "bg", "wide", "wide_bg", "wide_fg" or empty. (wide and wide_bg is the same as bg, but will also highlight surrounding characters, wide_fg acts accordingly but with fg)
				after = "fg", -- "fg" or "bg" or empty
				pattern = [[.*<(KEYWORDS)\s*:]], -- pattern or table of patterns, used for highlighting (vim regex)
				comments_only = true, -- uses treesitter to match keywords in comments only
				max_line_len = 400, -- ignore lines longer than this
				exclude = {}, -- list of file types to exclude highlighting
			},
			-- list of named colors where we try to extract the guifg from the
			-- list of highlight groups or use the hex color if hl not found as a fallback
			colors = {
				error = { "DiagnosticError", "ErrorMsg", "#DC2626" },
				warning = { "DiagnosticWarn", "WarningMsg", "#FBBF24" },
				info = { "DiagnosticInfo", "#2563EB" },
				hint = { "DiagnosticHint", "#10B981" },
				default = { "Identifier", "#7C3AED" },
				test = { "Identifier", "#FF00FF" },
			},
			search = {
				command = "rg",
				args = {
					"--color=never",
					"--no-heading",
					"--with-filename",
					"--line-number",
					"--column",
				},
				-- regex that will be used to match keywords.
				-- don't replace the (KEYWORDS) placeholder
				pattern = [[\b(KEYWORDS):]], -- ripgrep regex
				-- pattern = [[\b(KEYWORDS)\b]], -- match without the extra colon. You'll likely get false positives
			},
		},
	},
	{
		"leath-dub/snipe.nvim",
		keys = {
			{
				"gb",
				function()
					require("snipe").open_buffer_menu()
				end,
				desc = "Open Snipe buffer menu",
			},
		},
		opts = {},
	},
	{
		"brianhuster/live-preview.nvim",
		cmd = "LivePreview",
		-- no telescope dependency: listing it here would drag telescope in as a hard dep
		-- of a command-only plugin
		opts = {
			port = 5500, -- Port to run the live preview server on.
			browser = "default", -- Terminal command to open the browser for live-previewing (eg. 'firefox', 'flatpak run com.vivaldi.Vivaldi'). By default, it will use the default browser.
			dynamic_root = false, -- If true, the plugin will set the root directory to the previewed file's directory. If false, the root directory will be the current working directory (`:lua print(vim.uv.cwd())`).
			sync_scroll = false, -- If true, the plugin will sync the scrolling in the browser as you scroll in the Markdown files in Neovim.
			picker = nil, -- Picker to use for opening files. 3 choices are available: 'telescope', 'fzf-lua', 'mini.pick'. If nil, the plugin look for the first available picker when you call the `pick` command.
		},
	},
	-- opts = {} required: without it lazy never calls setup() and the plugin does nothing
	{
		"dmmulroy/ts-error-translator.nvim",
		-- BufReadPre, not ft: see colorizer.lua
		event = {
			"BufReadPre *.{js,jsx,mjs,cjs,ts,tsx,mts,cts}",
			"BufNewFile *.{js,jsx,mjs,cjs,ts,tsx,mts,cts}",
		},
		-- the plugin's default list has vtsls but not tsc
		opts = { servers = { "tsc", "vtsls" } },
		config = function(_, opts)
			local translator = require("ts-error-translator")
			translator.setup(opts)
			-- tsc pulls its diagnostics (textDocument/diagnostic) and the plugin
			-- only hooks pushed ones, so translate the pulled items here
			local pull = vim.lsp.handlers["textDocument/diagnostic"]
			vim.lsp.handlers["textDocument/diagnostic"] = function(err, result, ctx)
				local client = vim.lsp.get_client_by_id(ctx.client_id)
				if result and result.items and client and vim.tbl_contains(opts.servers, client.name) then
					for _, diag in ipairs(result.items) do
						local parsed = diag.code
							and translator.parse_errors(("TS%s: %s"):format(diag.code, diag.message))
						local improved = parsed and parsed[1] and parsed[1].improvedError
						if improved then
							diag.message = improved.body
						end
					end
				end
				return pull(err, result, ctx)
			end
		end,
	},
	-- context-aware commentstring for gcc in jsx/tsx (native {/* */} inside JSX)
	{ "folke/ts-comments.nvim", event = "VeryLazy", opts = {} },
	{
		"nacro90/numb.nvim",
		event = "CmdlineEnter",
		config = function()
			require("numb").setup()
		end,
	},
	{
		"shortcuts/no-neck-pain.nvim",
		version = "*",
		-- VimEnter, not cmd: enableOnVimEnter = "safe" below only fires if the plugin is
		-- already loaded, and with a cmd trigger the startup auto-enable never happened
		event = "VimEnter",
		keys = { { "<leader>np", "<cmd>NoNeckPain<CR>", desc = "No[N]eck[Pain]" } },
		config = function()
			require("no-neck-pain").setup({
				width = 150,
				autocmds = {
					-- When `true`, enables the plugin when you start Neovim.
					-- If the main window is  a side tree (e.g. NvimTree) or a dashboard, the command is delayed until it finds a valid window.
					-- The command is cleaned once it has successfuly ran once.
					-- When `safe`, debounces the plugin before enabling it.
					-- This is recommended if you:
					--  - use a dashboard plugin, or something that also triggers when Neovim is entered.
					--  - usually leverage commands such as `nvim +line file` which are executed after Neovim has been entered.
					---@type boolean | "safe"
					enableOnVimEnter = "safe",
					-- When `true`, enables the plugin when you enter a new Tab.
					-- note: it does not trigger if you come back to an existing tab, to prevent unwanted interfer with user's decisions.
					---@type boolean
					enableOnTabEnter = false,
					-- When `true`, reloads the plugin configuration after a colorscheme change.
					---@type boolean
					reloadOnColorSchemeChange = false,
					-- When `true`, entering one of no-neck-pain side buffer will automatically skip it and go to the next available buffer.
					---@type boolean
					skipEnteringNoNeckPainBuffer = false,
				},
				buffers = {
					scratchPad = {
						-- set to `false` to
						-- disable auto-saving
						enabled = true,
						-- set to `nil` to default
						-- to current working directory
						location = "~/Documents/",
					},
					bo = {
						filetype = "md",
					},
				},
			})
		end,
	},
	{
		"windwp/nvim-ts-autotag",
		-- BufReadPre, not ft: see colorizer.lua
		event = {
			"BufReadPre *.{html,htm,jsx,tsx,vue,svelte,xml}",
			"BufNewFile *.{html,htm,jsx,tsx,vue,svelte,xml}",
		},
		config = function()
			require("nvim-ts-autotag").setup({
				opts = {
					-- Defaults
					enable_close = true, -- Auto close tags
					enable_rename = true, -- Auto rename pairs of tags
					enable_close_on_slash = false, -- Auto close on trailing </
				},
				-- Also override individual filetype configs, these take priority.
				-- Empty by default, useful if one of the "opts" global settings
				-- doesn't work well in a specific filetype
				per_filetype = {
					["html"] = {
						enable_close = false,
					},
				},
			})
		end,
	},
	{
		"josephburgess/nvumi",
		cmd = "Nvumi",
		dependencies = { "folke/snacks.nvim" },
		opts = {
			virtual_text = "newline", -- or "inline"
			prefix = " 🚀 ", -- prefix shown before the output
			date_format = "iso", -- or: "uk", "us", "long"
			keys = {
				run = "<CR>", -- run/refresh calculations
				reset = "R", -- reset buffer
				yank = "<leader>y", -- yank output of current line
				yank_all = "<leader>Y", -- yank all outputs
			},
			-- see below for more on custom conversions/functions
			custom_conversions = {},
			custom_functions = {},
		},
	},
	-- Better increase/descrease
	{
		"monaqa/dial.nvim",
    -- stylua: ignore
    keys = {
      { "<C-a>", function() return require("dial.map").inc_normal() end, expr = true, desc = "Increment" },
      { "<C-x>", function() return require("dial.map").dec_normal() end, expr = true, desc = "Decrement" },
    },
		config = function()
			local augend = require("dial.augend")
			require("dial.config").augends:register_group({
				default = {
					augend.integer.alias.decimal,
					augend.integer.alias.hex,
					augend.date.alias["%Y/%m/%d"],
					augend.constant.alias.bool,
					augend.semver.alias.semver,
					augend.constant.new({ elements = { "let", "const" } }),
				},
			})
		end,
	},
}
