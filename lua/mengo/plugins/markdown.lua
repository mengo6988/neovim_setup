return {
	{
		"MeanderingProgrammer/render-markdown.nvim",
		-- BufReadPre, not ft: see colorizer.lua. All four markdown plugins must move, or the replay stays
		event = { "BufReadPre *.{md,markdown}", "BufNewFile *.{md,markdown}" },
		-- Defaults paint full-width bars on every heading and code block (darker
		-- still with Catppuccin's transparent background) and flip the cursor line
		-- to raw text while reading. These keep them to the text's width, render
		-- in every mode, and show raw text only on the line being edited.
		opts = {
			render_modes = true,
			anti_conceal = { disabled_modes = { "n", "c" } },
			heading = {
				sign = false,
				icons = { "# ", "## ", "### ", "#### ", "##### ", "###### " },
				position = "inline",
				width = "block",
				left_pad = 1,
				right_pad = 2,
			},
			code = {
				sign = false,
				width = "block",
				left_pad = 2,
				right_pad = 2,
				min_width = 60,
				border = "thin",
				language_icon = false,
			},
			bullet = { icons = { "•", "◦" } },
			pipe_table = { preset = "round" },
		},
		dependencies = { "nvim-treesitter/nvim-treesitter", "echasnovski/mini.nvim" }, -- if you use the mini.nvim suite
		-- dependencies = { 'nvim-treesitter/nvim-treesitter', 'echasnovski/mini.icons' }, -- if you use standalone mini plugins
		-- dependencies = { 'nvim-treesitter/nvim-treesitter', 'nvim-tree/nvim-web-devicons' }, -- if you prefer nvim-web-devicons
	},
	{
		"3rd/image.nvim",
		build = false, -- so that it doesn't build the rock https://github.com/3rd/image.nvim/issues/91#issuecomment-2453430239
		event = { "BufReadPre *.{md,markdown}", "BufNewFile *.{md,markdown}" },
		opts = {},
		config = function()
			require("image").setup({
				backend = "kitty",
				kitty_method = "normal",
				processor = "magick_cli", -- or "magick_cli"
				integrations = {
					markdown = {
						enabled = true,
						clear_in_insert_mode = false,
						download_remote_images = true,
						only_render_image_at_cursor = true,
						floating_windows = false, -- if true, images will be rendered in floating markdown windows
						filetypes = { "markdown", "vimwiki" }, -- markdown extensions (ie. quarto) can go here
					},
					neorg = {
						enabled = true,
						filetypes = { "norg" },
					},
					typst = {
						enabled = true,
						filetypes = { "typst" },
					},
					html = {
						enabled = false,
					},
					css = {
						enabled = false,
					},
				},
				max_width = nil,
				max_height = nil,
				max_width_window_percentage = nil,
				max_height_window_percentage = 40,
				window_overlap_clear_enabled = false, -- toggles images when windows are overlapped
				window_overlap_clear_ft_ignore = { "cmp_menu", "cmp_docs", "" },
				editor_only_render_when_focused = true, -- auto show/hide images when the editor gains/looses focus
				tmux_show_only_in_active_window = true, -- auto show/hide images in the correct Tmux window (needs visual-activity off)
				hijack_file_patterns = { "*.png", "*.jpg", "*.jpeg", "*.gif", "*.webp", "*.avif" }, -- render image files as images when opened
			})
		end,
	},
	{
		"3rd/diagram.nvim",
		-- lazy trigger matters: eager load here drags image.nvim in at startup
		event = { "BufReadPre *.{md,markdown}", "BufNewFile *.{md,markdown}" },
		dependencies = {
			"3rd/image.nvim",
		},
		opts = { -- you can just pass {}, defaults below
			renderer_options = {
				mermaid = {
					background = nil, -- nil | "transparent" | "white" | "#hex"
					theme = nil, -- nil | "default" | "dark" | "forest" | "neutral"
					scale = 1, -- nil | 1 (default) | 2  | 3 | ...
					width = nil, -- nil | 800 | 400 | ...
					height = nil, -- nil | 600 | 300 | ...
				},
				plantuml = {
					charset = nil,
				},
				d2 = {
					theme_id = nil,
					dark_theme_id = nil,
					scale = nil,
					layout = nil,
					sketch = nil,
				},
			},
		},
	},
}
