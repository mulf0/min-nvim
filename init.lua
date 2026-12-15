-- Neovim 0.11.3+; use a Nerd Font in your terminal.
vim.g.mapleader = " "
vim.g.maplocalleader = " "
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

vim.opt.termguicolors = true
vim.opt.number = true
vim.opt.mouse = "a"
-- Yank/delete/paste use the system clipboard (`wl-copy` detected as provider).
vim.opt.clipboard = "unnamedplus"
vim.opt.signcolumn = "yes"
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.updatetime = 250
vim.opt.completeopt = { "menu", "menuone", "noselect" }
vim.opt.laststatus = 3
vim.opt.cmdheight = 0

vim.opt.scrolloff = 8
vim.opt.winborder = "rounded"
-- Break soft-wrapped lines at word boundaries.
vim.opt.linebreak = true

vim.diagnostic.config({
	virtual_text = false,
	virtual_lines = false,
	signs = false,
	underline = false,
})

vim.filetype.add({ extension = { sol = "solidity" } })

-- Disable macro recording without losing command-line and search history.
vim.keymap.set({ "n", "x" }, "q", "<Nop>")
for _, key in ipairs({ "q:", "q/", "q?" }) do
	vim.keymap.set("n", key, key)
end

-- Spell checking only in markdown.
vim.api.nvim_create_autocmd("FileType", {
	pattern = "markdown",
	callback = function()
		vim.opt_local.spell = true
	end,
})

-- 4-space indents for SQL; the runtime ftplugin sets none, so these stay at
-- the global defaults (sw=8, ts=8, no expandtab).
vim.api.nvim_create_autocmd("FileType", {
	pattern = "sql",
	callback = function()
		vim.opt_local.expandtab = true
		vim.opt_local.tabstop = 4
		vim.opt_local.softtabstop = 4
		vim.opt_local.shiftwidth = 4
	end,
})

-- Flash the yanked region.
vim.api.nvim_create_autocmd("TextYankPost", {
	group = vim.api.nvim_create_augroup("yank-highlight", { clear = true }),
	callback = function()
		vim.hl.on_yank()
	end,
})

-- Bootstrap the plugin manager.
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
	local output = vim.fn.system({
		"git",
		"clone",
		"--filter=blob:none",
		"--branch=stable",
		"https://github.com/folke/lazy.nvim.git",
		lazypath,
	})
	if vim.v.shell_error ~= 0 then
		error("Failed to install lazy.nvim:\n" .. output)
	end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
	{
		"vague-theme/vague.nvim",
		lazy = false,
		priority = 1000,
		config = function()
			require("vague").setup({
				colors = {
					bg = "#161514",
					inactiveBg = "#1e1c1a",
					fg = "#bfb8ae",
					floatBorder = "#7a7168",
					line = "#272421",
					comment = "#756b62",
					builtin = "#b3bc98",
					func = "#d5a57e",
					string = "#a8be93",
					number = "#d1a377",
					property = "#bbb0a3",
					constant = "#bfae95",
					parameter = "#c4a495",
					visual = "#37312c",
					error = "#bc826f",
					warning = "#dbb984",
					hint = "#a4b08e",
					operator = "#a69b8f",
					keyword = "#cc957b",
					type = "#d5b886",
					search = "#4a3d31",
					plus = "#9fb889",
					delta = "#dbb984",
				},
				on_highlights = function(hl, colors)
					hl["@lsp.type.property"] = { link = "@property" }
					hl["@lsp.typemod.function.declaration"] = { link = "@function" }

					hl.FloatBorder = { fg = colors.floatBorder, bg = colors.inactiveBg }
					hl.PmenuSel = { fg = colors.fg, bg = colors.visual }
					hl.StatusLineNC = { fg = colors.comment, bg = colors.inactiveBg }
					hl.CurSearch = { fg = colors.bg, bg = colors.delta }
					hl.IncSearch = { fg = colors.bg, bg = colors.delta }

					hl.Error = { fg = colors.error, bg = "#2c211e", bold = true }
					hl.ExtraWhitespace = { bg = "#2c211e" }
					hl.NeoTreeGitUntracked = { fg = colors.constant, italic = true }

					hl.DiffAdd = { bg = "#24291f" }
					hl.DiffChange = { bg = "#2d261e" }
					hl.DiffDelete = { bg = "#2c211e" }
					hl.DiffText = { bg = "#46392a" }
				end,
			})
			vim.cmd.colorscheme("vague")

			vim.g.terminal_color_4 = "#94a39b"
			vim.g.terminal_color_6 = "#a4b08e"
			vim.g.terminal_color_9 = "#ca9380"
			vim.g.terminal_color_10 = "#b2c79e"
			vim.g.terminal_color_11 = "#e3c696"
			vim.g.terminal_color_12 = "#a8b5ae"
			vim.g.terminal_color_13 = "#cfb3a5"
			vim.g.terminal_color_14 = "#b3bc98"
			vim.g.terminal_color_15 = "#c9c2b8"
		end,
	},
	{
		"nvim-tree/nvim-web-devicons",
		lazy = false,
		opts = {},
	},
	{
		"folke/snacks.nvim",
		lazy = false,
		priority = 900,
		opts = {
			-- Neovim notifications
			-- snacks notifier instead of the message line.
			notifier = { enabled = true, timeout = 3000 },
			picker = {
				enabled = true,
				-- Include hidden files while respecting ignore rules.
				-- Exclude Git's internal database.
				sources = {
					files = {
						hidden = true,
						ignored = false,
						exclude = { ".git" },
						icons = { files = { enabled = false } },
					},
					grep = {
						hidden = true,
						ignored = false,
						exclude = { ".git" },
						icons = { files = { enabled = false } },
					},
				},
			},
		},
		keys = {
			{
				"<leader>q",
				function()
					vim.diagnostic.setqflist({ open = true })
				end,
				desc = "Diagnostics quickfix list",
			},
			{
				"<leader>sg",
				function()
					require("snacks").picker.grep({ cwd = vim.fn.getcwd() })
				end,
				desc = "Search file contents (cwd)",
			},
			{
				"<leader>sf",
				function()
					require("snacks").picker.files({ cwd = vim.fn.getcwd() })
				end,
				desc = "Search filenames (cwd)",
			},
			{
				"<leader>gs",
				function()
					require("snacks").picker.git_status()
				end,
				desc = "Git status",
			},
			{
				"<leader>gl",
				function()
					require("snacks").picker.git_log()
				end,
				desc = "Git log",
			},
		},
	},
	{
		"folke/flash.nvim",
		opts = {
			search = { multi_window = false },
			modes = {
				search = { enabled = false },
				char = { enabled = false },
			},
			prompt = { win_config = { border = "none" } },
		},
		keys = {
			{
				"s",
				mode = "n",
				function()
					require("flash").jump()
				end,
				desc = "Flash in current buffer",
			},
		},
	},
	{
		"nvim-neo-tree/neo-tree.nvim",
		branch = "v3.x",
		lazy = false,
		dependencies = {
			"nvim-lua/plenary.nvim",
			"MunifTanjim/nui.nvim",
			"nvim-tree/nvim-web-devicons",
		},
		keys = {
			{ "<C-e>", "<Cmd>Neotree toggle<CR>", desc = "Toggle file tree" },
		},
		opts = function()
			local file_renderer = vim.tbl_filter(function(component)
				return component[1] ~= "icon"
			end, vim.deepcopy(require("neo-tree.defaults").renderers.file))
			return {
				popup_border_style = "rounded",
				filesystem = {
					follow_current_file = { enabled = true },
					filtered_items = { visible = true, hide_dotfiles = false },
					renderers = { file = file_renderer },
				},
				event_handlers = {
					{
						event = "file_opened",
						handler = function()
							require("neo-tree.command").execute({ action = "close" })
						end,
					},
				},
			}
		end,
	},
	{
		"echasnovski/mini.statusline",
		dependencies = {
			{ "nvim-mini/mini-git", main = "mini.git", opts = {} },
		},
		opts = {
			use_icons = false,
			content = {
				active = function()
					local statusline = require("mini.statusline")
					local parts = {
						"%#StatusLine#" .. statusline.section_mode({ trunc_width = 120 }),
					}
					for _, section in ipairs({
						statusline.section_git({ trunc_width = 40, icon = "git:" }),
						statusline.section_diff({ trunc_width = 75 }),
					}) do
						if section ~= "" then
							parts[#parts + 1] = "%#MiniStatuslineDevinfo#" .. section
						end
					end
					parts[#parts + 1] = "%<%#MiniStatuslineFilename#%f%m%r"
					return "%#StatusLine# " .. table.concat(parts, "%#StatusLineNC# // ") .. "%="
				end,
				inactive = function()
					return "%#MiniStatuslineInactive#%f%m%r%="
				end,
			},
		},
	},
	-- Start screen, set up like `glepnir/dashboard-nvim` per |MiniStarter-example-config|.
	-- The doc's example uses `sections.telescope()`; this config uses snacks.picker.
	require("plugins.conform"),
	{
		"folke/which-key.nvim",
		commit = "3aab2147e74890957785941f0c1ad87d0a44c15a",
		event = "VeryLazy",
		opts = {
			preset = "helix",
			spec = {
				{ "<leader>s", group = "Search" },
				{ "<leader>g", group = "Git" },
				{ "<leader>w", group = "Workspace" },
				{ "<leader>t", group = "Toggle" },
				{ "g", group = "Goto" },
				{ "gr", group = "LSP" },
			},
		},
	},
	{
		"saghen/blink.cmp",
		version = "1.*",
		dependencies = { "rafamadriz/friendly-snippets" },
		opts = {
			keymap = { preset = "enter" },
			completion = {
				-- Markdown: no automatic popup, but <C-space> still triggers manually.
				menu = {
					auto_show = function(ctx)
						return ctx.trigger.kind == "manual" or vim.bo.filetype ~= "markdown"
					end,
				},
				documentation = { auto_show = true },
			},
			sources = {
				default = { "lsp", "path", "snippets", "buffer" },
				providers = {
					lsp = { fallbacks = {} },
					path = { fallbacks = {} },
					buffer = {
						min_keyword_length = 3,
						score_offset = -5,
						max_items = 5,
						opts = {
							get_bufnrs = function()
								return { vim.api.nvim_get_current_buf() }
							end,
						},
					},
				},
			},
			fuzzy = { implementation = "prefer_rust" },
		},
	},
	-- Autopairs. mini.pairs only auto-creates `<CR>`/`<BS>` when unmapped, and
	-- blink.cmp applies its `<CR>` accept buffer-locally, falling back to the
	-- global mapping when there is nothing to accept.
	{
		"nvim-mini/mini.pairs",
		opts = {},
	},
	{
		"OXY2DEV/markview.nvim",
		lazy = false,
		dependencies = { "saghen/blink.cmp" },
		keys = {
			{ "<leader>tm", "<Cmd>Markview toggle<CR>", desc = "Toggle markdown preview" },
			{ "<leader>ts", "<Cmd>Markview splitToggle<CR>", desc = "Toggle markdown split" },
		},
	},
	{
		"neovim/nvim-lspconfig",
		dependencies = {
			{ "mason-org/mason.nvim", opts = {} },
			"WhoIsSethDaniel/mason-tool-installer.nvim",
		},
		config = function()
			require("mason-tool-installer").setup({
				ensure_installed = {
					"rust-analyzer",
					"gopls",
					"typescript-language-server",
					"lua-language-server",
					"nomicfoundation-solidity-language-server",
					"postgres-language-server",
					"stylua",
					"prettier",
					"biome",
					"oxfmt",
					"ruff",
				},
			})

			vim.lsp.config("*", {
				capabilities = require("blink.cmp").get_lsp_capabilities(),
			})
			vim.lsp.config("lua_ls", {
				settings = {
					Lua = {
						runtime = { version = "LuaJIT" },
						diagnostics = { globals = { "vim" } },
						workspace = {
							library = { vim.env.VIMRUNTIME },
							checkThirdParty = false,
						},
					},
				},
			})

			vim.lsp.config("postgres_lsp", {
				workspace_required = false,
				settings = {
					format = {
						enabled = true,
						keywordCase = "upper",
						typeCase = "upper",
						indentSize = 4,
					},
				},
			})

			vim.lsp.config("rust_analyzer", {
				settings = {
					["rust-analyzer"] = {
						cachePriming = { enable = false },
						lru = { capacity = 64 },
						numThreads = 4,
						procMacro = { processes = 1 },
					},
				},
			})

			vim.lsp.enable("rust_analyzer")

			vim.lsp.enable({
				"rust_analyzer",
				"gopls",
				"ts_ls",
				"lua_ls",
				"solidity_ls_nomicfoundation",
				"postgres_lsp",
			})

			-- LSP keymaps, restored from the old lua/config/lsp.lua. `g`-prefixed goto
			-- stays as before; picker-based ones replace the 0.12 defaults.
			vim.api.nvim_create_autocmd("LspAttach", {
				group = vim.api.nvim_create_augroup("lsp-attach", { clear = true }),
				callback = function(event)
					local client = vim.lsp.get_client_by_id(event.data.client_id)
					local buf = event.buf
					local map = function(keys, rhs, desc)
						vim.keymap.set("n", keys, rhs, { buffer = buf, desc = desc })
					end
					local pick = function(source)
						return function()
							require("snacks").picker[source]()
						end
					end

					map("K", function()
						vim.lsp.buf.hover({ border = "rounded" })
					end, "Hover")
					vim.keymap.set("i", "<C-s>", function()
						vim.lsp.buf.signature_help({ border = "rounded" })
					end, { buffer = buf, desc = "Signature help" })

					map("gd", pick("lsp_definitions"), "Goto definition")
					map("gD", vim.lsp.buf.declaration, "Goto declaration")
					map("grr", pick("lsp_references"), "References")
					map("gri", pick("lsp_implementations"), "Implementation")
					map("grt", pick("lsp_type_definitions"), "Type definition")
					map("gO", pick("lsp_symbols"), "Document symbols")
					map("<leader>ws", pick("lsp_workspace_symbols"), "Workspace symbols")

					if client and client:supports_method("textDocument/documentHighlight") then
						local group = vim.api.nvim_create_augroup("lsp-highlight", { clear = false })
						vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
							buffer = buf,
							group = group,
							callback = vim.lsp.buf.document_highlight,
						})
						vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
							buffer = buf,
							group = group,
							callback = vim.lsp.buf.clear_references,
						})
					end

					if client and client:supports_method("textDocument/inlayHint") then
						map("<leader>th", function()
							vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = buf }))
						end, "Toggle inlay hints")
					end
				end,
			})
		end,
	},
}, {
	install = { colorscheme = { "vague" } },
	ui = { border = "rounded" },
})
