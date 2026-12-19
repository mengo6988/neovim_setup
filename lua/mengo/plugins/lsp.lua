return {
	{
		"saghen/blink.cmp",
		event = "InsertEnter",
		-- optional: provides snippets for the snippet source
		dependencies = {
			"moyiz/blink-emoji.nvim",
			"rafamadriz/friendly-snippets",
			{ "delphinus/blink-cmp-digraphs", version = "*" },
		},
		-- v2 is in development with breaking changes; stay on stable 1.x until it settles
		version = "1.*",
		---@module 'blink.cmp'
		---@type blink.cmp.Config
		opts = {
			keymap = {
				["<C-e>"] = { "hide" },
				["<C-y>"] = { "select_and_accept" },

				["<C-p>"] = { "select_prev", "fallback" },
				["<C-n>"] = { "show", "select_next", "fallback" },

				["<C-b>"] = { "scroll_documentation_up", "fallback" },
				["<C-f>"] = { "scroll_documentation_down", "fallback" },

				["<Tab>"] = {},
				["<S-Tab>"] = {},
				["<C-k>"] = {}, -- LuaSnip jump-back (snippets.lua); blink's default preset would shadow it
			},

			appearance = {
				-- use_nvim_cmp_as_default = true,
				nerd_font_variant = "mono",
			},
			completion = {
				menu = {
					border = vim.g.border_style,
					min_width = 20,
					max_height = 15,
					scrollbar = false,
					draw = {
						columns = { { "label", "label_description", gap = 0 }, { "kind_icon", "kind" } },
						treesitter = { "lsp" },
					},
				},
				documentation = {
					auto_show = true,
					auto_show_delay_ms = 0,
					window = {
						min_width = 15,
						max_width = 80,
						max_height = 25,
						border = vim.g.border_style,
					},
				},
			},
			-- experimental signature help support
			signature = {
				enabled = true,
				window = { border = vim.g.border_style },
			},
			snippets = {
				preset = "luasnip",
			},
			sources = {
				-- obsidian completions arrive through `lsp`: obsidian.nvim 3.x runs its own
				-- in-process server (obsidian-ls) instead of registering cmp/blink sources.
				default = { "lsp", "path", "snippets", "buffer", "digraphs" },
				-- markdown in default would load render-markdown on the first completion in any filetype;
				-- emoji triggers on `:`, so Lua method calls would pop emoji
				per_filetype = {
					markdown = { inherit_defaults = true, "markdown", "emoji" },
					gitcommit = { inherit_defaults = true, "emoji" },
					sql = { inherit_defaults = true, "dadbod" },
					mysql = { inherit_defaults = true, "dadbod" },
					plsql = { inherit_defaults = true, "dadbod" },
				},
				providers = {
					dadbod = { name = "Dadbod", module = "vim_dadbod_completion.blink" },
					lsp = { score_offset = 1000 }, -- extreme priority so fuzzy matches never bury real LSP results
					path = { score_offset = 3 },
					buffer = { score_offset = -150, min_keyword_length = 3 },
					snippets = {
						name = "Snippets",
						module = "blink.cmp.sources.snippets",
						score_offset = -100,
						min_keyword_length = 3,
					},
					markdown = {
						name = "RenderMarkdown",
						module = "render-markdown.integ.blink",
						fallbacks = { "lsp" },
					},
					digraphs = {
						name = "Digraphs",
						module = "blink-cmp-digraphs",
						min_keyword_length = 0,
						score_offset = -3, -- keep digraphs below real completions
					},
					emoji = {
						module = "blink-emoji",
						name = "Emoji",
						score_offset = 15, -- Tune by preference
						opts = { insert = true }, -- Insert emoji (default) or complete its name
					},
				},
			},
		},
		-- allows extending the providers array elsewhere in your config
		-- without having to redefine it
		opts_extend = { "sources.default" },
	},
	{
		"neovim/nvim-lspconfig",
		event = { "BufReadPre", "BufNewFile" },
		dependencies = {
			"mason-org/mason.nvim",
			"mason-org/mason-lspconfig.nvim",
			"WhoIsSethDaniel/mason-tool-installer.nvim",
			"saghen/blink.cmp",
			"j-hui/fidget.nvim",
			{
				"folke/lazydev.nvim",
				opts = {
					library = {
						{ path = "${3rd}/luv/library", words = { "vim%.uv" } },
					},
				},
			},
		},

		config = function()
			require("fidget").setup({
				notification = {
					override_vim_notify = false,
				},
			})

			-- Server configs via native vim.lsp.config (merged with nvim-lspconfig defaults);
			-- mason-lspconfig v2 auto-enables every mason-installed server.
			vim.lsp.config("*", {
				capabilities = require("blink.cmp").get_lsp_capabilities(),
			})

			vim.lsp.config("lua_ls", {
				settings = {
					Lua = {
						diagnostics = {
							globals = { "vim" },
						},
					},
				},
			})

			vim.lsp.config("gopls", {
				settings = {
					gopls = {
						completeUnimported = true,
						usePlaceholders = true,
						analyses = {
							unusedparams = true,
						},
					},
				},
			})

			vim.lsp.config("clangd", {
				cmd = {
					"clangd",
					"--offset-encoding=utf-16",
				},
			})

			-- Foundry vs Hardhat settings, detected per-project at server start.
			-- before_init (not a startup-time computation) so :cd-ing between
			-- foundry/hardhat projects in one session picks the right settings.
			vim.lsp.config("solidity_ls_nomicfoundation", {
				before_init = function(_, config)
					local root = config.root_dir or vim.fn.getcwd()
					local is_foundry = vim.fn.filereadable(root .. "/foundry.toml") == 1
						or vim.fn.filereadable(root .. "/remappings.txt") == 1
					config.settings = is_foundry
							and {
								noHardHat = true,
								solidity = {
									packageDefaultDependenciesDirectory = "lib",
									formatter = "forge fmt",
								},
							}
						or {
							solidity = {
								includePath = "",
								remapping = {},
							},
						}
				end,
			})

			-- upstream falls back to a .git root and lists markdown, so every note in a repo got a tailwind server
			local tailwind_root = vim.lsp.config.tailwindcss.root_dir
			vim.lsp.config("tailwindcss", {
				filetypes = vim.tbl_filter(function(ft)
					return ft ~= "markdown" and ft ~= "mdx"
				end, vim.lsp.config.tailwindcss.filetypes),
				-- the .git fallback gave backends and this repo a ~290 MB server; start only where tailwind is used
				root_dir = function(bufnr, on_dir)
					tailwind_root(bufnr, function(root)
						if not root then
							return
						end
						local pkg = root .. "/package.json"
						local uses = vim.fn.filereadable(pkg) == 1
							and table.concat(vim.fn.readfile(pkg), "\n"):find('"tailwindcss"', 1, true)
						if uses or #vim.fn.glob(root .. "/{tailwind,postcss}.config.*", false, true) > 0 then
							on_dir(root)
						end
					end)
				end,
			})

			-- not a Mason package: runs the repo's own oxlint, and only starts under an oxlint config.
			-- upstream looks only in root_dir/node_modules; workspaces hoist the binary above apps/<app>.
			-- upstream calls on_dir(nil) when no config is found (single-file mode, lspconfig #4509), and
			-- the cmd below then finds ~/node_modules/.bin/oxlint from any cwd under $HOME.
			local oxlint_root = vim.lsp.config.oxlint.root_dir
			vim.lsp.config("oxlint", {
				root_dir = function(bufnr, on_dir)
					oxlint_root(bufnr, function(root)
						if root then
							on_dir(root)
						end
					end)
				end,
				cmd = function(dispatchers, config)
					local root = vim.fs.root(config.root_dir or vim.fn.getcwd(), function(name, path)
						return name == "node_modules" and vim.fn.executable(path .. "/node_modules/.bin/oxlint") == 1
					end)
					local bin = root and root .. "/node_modules/.bin/oxlint" or "oxlint"
					return vim.lsp.rpc.start({ bin, "--lsp" }, dispatchers)
				end,
			})
			vim.lsp.enable("oxlint")

			vim.lsp.config("typos_lsp", {
				init_options = { diagnosticSeverity = "Hint" }, -- default is "Info"; Hint keeps it quiet in the gutter
			})

			-- TS 7 removed baseUrl (NestJS's default tsconfig still sets it), so tsc can't
			-- resolve `src/...` imports there. Such projects get vtsls; everything else gets tsc.
			-- shortcut: reads only the nearest tsconfig, not its `extends` chain; follow it if a monorepo base sets baseUrl.
			local function uses_base_url(bufnr)
				local dir = vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr))
				local tsconfig = vim.fs.find({ "tsconfig.json", "jsconfig.json" }, { upward = true, path = dir })[1]
				local ok, lines = pcall(vim.fn.readfile, tsconfig or "")
				for _, line in ipairs(ok and lines or {}) do
					if line:find('^%s*"baseUrl"%s*:') then
						return true
					end
				end
				return false
			end
			local vtsls_root_dir = vim.lsp.config.vtsls.root_dir
			vim.lsp.config("vtsls", {
				root_dir = function(bufnr, on_dir)
					if uses_base_url(bufnr) then
						vtsls_root_dir(bufnr, on_dir)
					end
				end,
			})
			-- upstream's tsc root_dir runs `tsc --version` on node_modules/.bin/tsc, then on PATH, and waits
			-- for both: ~115 ms before the first TS/JS buffer of every nvim. Local TS in these repos is 5.x,
			-- so the probe always lands on Mason's TS 7 tsc anyway.
			-- shortcut: a repo that pins its own TS 7 still gets Mason's tsc; restore upstream's probe if one does.
			vim.lsp.config("tsc", {
				cmd = { vim.fn.stdpath("data") .. "/mason/bin/tsc", "--lsp", "--stdio" },
				root_dir = function(bufnr, on_dir)
					-- baseUrl projects get vtsls; Deno dirs get neither
					if uses_base_url(bufnr) or vim.fs.root(bufnr, { "deno.json", "deno.jsonc", "deno.lock" }) then
						return
					end
					local locks = { "package-lock.json", "yarn.lock", "pnpm-lock.yaml", "bun.lockb", "bun.lock" }
					on_dir(vim.fs.root(bufnr, { locks, { ".git" } }) or vim.fn.getcwd())
				end,
			})

			-- Single source of truth for what Mason installs: add an LSP server here
			-- (and, if it needs settings, a vim.lsp.config() call above) and it's
			-- covered; the formatters list also carries linters, and mirrors conform's
			-- formatters_by_ft (plugins/init.lua) plus nvim-lint's linters_by_ft.
			-- rustfmt is excluded — it comes from rustup, not Mason.
			local servers = {
				"lua_ls",
				"rust_analyzer",
				"clangd",
				"tsc", -- TypeScript 7 native LSP; no tsserver plugins (Vue, Next), use vtsls if a project needs one
				"vtsls", -- only for projects whose tsconfig sets baseUrl (see uses_base_url above)
				"ty", -- Astral's Python type checker LSP (replaced pyright)
				"solidity_ls_nomicfoundation",
				"gopls",
				"typos_lsp",
				"tailwindcss",
				"emmet_language_server",
				"bashls",
				"jsonls",
				"dockerls",
				"docker_compose_language_service",
				"prismals",
				"phpactor",
				"move_analyzer",
				"jdtls",
			}
			local formatters = { "stylua", "prettier", "black", "isort", "ruff", "clang-format", "eslint_d" }
			local ensure_installed = {}
			vim.list_extend(ensure_installed, servers)
			vim.list_extend(ensure_installed, formatters)

			require("mason").setup()
			require("mason-tool-installer").setup({
				ensure_installed = ensure_installed,
				auto_update = false, -- updating uninstalls first; quitting nvim mid-update deleted eslint_d on 2026-12-06
				debounce_hours = 12,
			})
			require("mason-lspconfig").setup({
				-- eslint-lsp is installed in mason but eslint runs via nvim-lint (eslint_d);
				-- exclude it so diagnostics don't double-report. pyright stays installed in
				-- mason after the switch to ty, and would otherwise auto-enable beside it.
				automatic_enable = { exclude = { "eslint", "pyright" } },
			})

			vim.diagnostic.config({
				virtual_text = false,
				update_in_insert = false,
				-- jump({ float = true }) is deprecated in 0.12; on_jump applies to every jump incl. builtin [d / ]d
				jump = {
					on_jump = function(_, bufnr)
						vim.diagnostic.open_float({ bufnr = bufnr, scope = "cursor", focus = false })
					end,
				},
				float = {
					focusable = false,
					style = "minimal",
					source = true,
					header = "",
					prefix = "",
				},
			})
		end,
	},
}
