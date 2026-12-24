return {
	"catgoose/nvim-colorizer.lua",
	-- BufReadPre, not ft: an ft plugin makes lazy replay every FileType autocmd, so treesitter started twice
	event = {
		"BufReadPre *.{css,scss,html,htm,js,jsx,mjs,cjs,ts,tsx,mts,cts}",
		"BufNewFile *.{css,scss,html,htm,js,jsx,mjs,cjs,ts,tsx,mts,cts}",
	},
	config = function()
		require("colorizer").setup({
			filetypes = {
				"css",
				"scss",
				"html",
				"javascript",
				"javascriptreact",
				"typescript",
				"typescriptreact",
			},
			options = {
				parsers = {
					css = true,
					-- lsp = true: tailwindcss-language-server is installed and
					-- auto-enabled, so it supplies colors alongside regex matching
					tailwind = { enable = true, lsp = true },
				},
				display = {
					mode = "foreground",
					disable_document_color = true,
				},
			},
		})
	end,
}
