return {
	-- Colorscheme: Everforest (matches system palette #141617 / #a7c080)
	{
		"sainnhe/everforest",
		lazy = false,
		priority = 1000,
		config = function()
			vim.g.everforest_background = "hard"
			vim.g.everforest_enable_italic = true
			vim.g.everforest_better_performance = 1
			vim.g.everforest_transparent_background = 1
			vim.g.everforest_float_style = "dim"
			vim.g.everforest_ui_contrast = "high"
			vim.cmd.colorscheme("everforest")

			local set = vim.api.nvim_set_hl
			set(0, "NormalFloat", { bg = "#1e2326" })
			set(0, "FloatBorder", { fg = "#2e383c", bg = "#1e2326" })
			set(0, "FloatTitle", { fg = "#a7c080", bg = "#1e2326", bold = true })
			set(0, "CursorLineNr", { fg = "#dbbc7f", bold = true })
			set(0, "WinSeparator", { fg = "#2e383c" })
			set(0, "TelescopeBorder", { fg = "#2e383c", bg = "#1e2326" })
			set(0, "TelescopeNormal", { bg = "#1e2326" })
			set(0, "TelescopePromptNormal", { bg = "#272e33" })
			set(0, "TelescopePromptBorder", { fg = "#2e383c", bg = "#272e33" })
			set(0, "TelescopePromptTitle", { fg = "#141617", bg = "#a7c080", bold = true })
			set(0, "TelescopePreviewTitle", { fg = "#141617", bg = "#7fbbb3", bold = true })
			set(0, "TelescopeResultsTitle", { fg = "#141617", bg = "#83c092", bold = true })
		end,
	},

	{ "nvim-tree/nvim-web-devicons", lazy = true },

	-- Statusline (lightweight)
	{
		"nvim-lualine/lualine.nvim",
		event = "VeryLazy",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		opts = function()
			-- Fondo principal #141617 y secundario un poco más claro (#24282b)
			local custom_everforest = require("lualine.themes.everforest")
			for _, mode in ipairs({ "normal", "insert", "visual", "replace", "command", "inactive" }) do
				if custom_everforest[mode] then
					if custom_everforest[mode].c then
						custom_everforest[mode].c.bg = "#1e2326"
					end
					if custom_everforest[mode].b then
						custom_everforest[mode].b.bg = "#272e33"
					end
				end
			end

			local icons = {
				diagnostics = { Error = " ", Warn = " ", Info = " ", Hint = " " },
				git = { added = " ", modified = " ", removed = " " },
			}

			-- Muestra los LSP activos en el buffer actual
			local lsp_status = {
				function()
					local clients = vim.lsp.get_clients({ bufnr = 0 })
					if next(clients) == nil then
						return ""
					end
					local names = {}
					for _, client in ipairs(clients) do
						-- Opcional: ignorar null-ls/none-ls si satura la barra
						table.insert(names, client.name)
					end
					return " " .. table.concat(names, ", ")
				end,
				color = { fg = "#a7c080", gui = "bold" }, -- Verde suave de Everforest
			}

			-- Avisa cuando estás grabando una macro (@a, @q, etc.)
			local macro_recording = {
				function()
					local reg = vim.fn.reg_recording()
					if reg == "" then
						return ""
					end
					return " @" .. reg
				end,
				color = { fg = "#e67e80", gui = "bold" }, -- Rojo suave de Everforest
			}

			return {
				options = {
					theme = custom_everforest,
					globalstatus = true,
					-- Separadores redondeados (requiere una Nerd Font)
					section_separators = { left = "", right = "" },
					component_separators = { left = "", right = "" },
					disabled_filetypes = {
						statusline = { "dashboard", "alpha", "snacks_dashboard" },
					},
				},
				sections = {
					lualine_a = {
						{
							function()
								return "          "
							end,
							padding = 0,
							color = { bg = "#141617" },
						},
						{
							"mode",
							-- Mantiene la barra compacta mostrando el icono + nombre corto
							fmt = function(str)
								return " " .. str:sub(1, 1)
							end,
							separator = { left = "", right = "" },
							right_padding = 2,
						},
					},
					lualine_b = {
						{ "branch", icon = "" },
						{
							"diff",
							symbols = {
								added = icons.git.added,
								modified = icons.git.modified,
								removed = icons.git.removed,
							},
						},
						{
							"diagnostics",
							symbols = icons.diagnostics,
						},
					},
					lualine_c = {
						{
							"filename",
							path = 1, -- Ruta relativa
							symbols = {
								modified = " ●",
								readonly = " ",
								unnamed = "[Sin nombre]",
							},
						},
					},
					lualine_x = {
						macro_recording,
						lsp_status,
						{
							-- Solo muestra la codificación si NO es utf-8 (evita ruido visual)
							"encoding",
							cond = function()
								return vim.bo.fileencoding ~= "" and vim.bo.fileencoding ~= "utf-8"
							end,
						},
						{ "filetype", icon_only = false },
					},
					lualine_y = {
						{ "progress", separator = " ", padding = { left = 1, right = 0 } },
						{ "location", padding = { left = 0, right = 1 } },
					},
					lualine_z = {
						{
							function()
								return " " .. os.date("%H:%M")
							end,
							separator = { left = "", right = "" },
						},
						{
							function()
								return "          "
							end,
							padding = 0,
							color = { bg = "#141617" },
						},
					},
				},
				extensions = { "quickfix", "lazy", "mason", "neo-tree", "trouble" },
			}
		end,
	},

	-- Indent guides (load only when reading a buffer)
	{
		"lukas-reineke/indent-blankline.nvim",
		main = "ibl",
		event = { "BufReadPost", "BufNewFile" },
		opts = {
			indent = { char = "│" },
			scope = { enabled = false }, -- scope is expensive
			exclude = { filetypes = { "help", "dashboard", "lazy", "mason", "neo-tree", "oil" } },
		},
	},

	-- Which-key (loads on first keypress)
	{
		"folke/which-key.nvim",
		event = "VeryLazy",
		opts = {
			preset = "modern",
			delay = 400,
			icons = { mappings = false },
			spec = {
				{ "<leader>b", group = "buffers" },
				{ "<leader>f", group = "find" },
				{ "<leader>g", group = "git" },
				{ "<leader>l", group = "lsp" },
				{ "<leader>s", group = "search" },
				{ "<leader>x", group = "diagnostics" },
			},
		},
	},

	-- Noice: cmdline flotante + notificaciones bonitas
	{
		"folke/noice.nvim",
		event = "VeryLazy",
		dependencies = {
			"MunifTanjim/nui.nvim",
			-- Opcional: si ya usas nvim-notify, noice lo aprovecha automáticamente
			-- "rcarriga/nvim-notify",
		},
		opts = {
			lsp = {
				-- Muestra progreso y mensajes de LSP como notificaciones
				progress = { enabled = true },
				-- override = { ["vim.notify"] = ... } si quieres forzar
			},
			cmdline = {
				enabled = true,
				-- Aquí está lo que buscas: menú flotante en vez de barra inferior
				view = "cmdline_popup",
				format = {
					cmdline = { pattern = "^:", icon = "", lang = "vim" },
					search_down = { kind = "search", pattern = "^/", icon = " ", lang = "regex" },
					search_up = { kind = "search", pattern = "^%?", icon = " ", lang = "regex" },
					filter = { pattern = "^:%s*!", icon = "$", lang = "bash" },
					lua = { pattern = "^:%s*lua%s+", icon = "", lang = "lua" },
					help = { pattern = "^:%s*he?l?p?%s+", icon = "" },
					input = { view = "cmdline_input", icon = "󰥻 " },
				},
			},
			messages = {
				enabled = true,
				-- Estilo de notificaciones (usa nvim-notify si está presente)
				view = "notify",
				view_error = "notify",
				view_warn = "notify",
				view_history = "messages",
				view_search = "virtualtext",
			},
			popupmenu = {
				enabled = true,
				backend = "nui",
			},
			notify = {
				enabled = true,
				-- Si tienes nvim-notify, sus opciones se pueden configurar aquí
				-- view = "notify",
			},
			presets = {
				bottom_search = false, -- búsqueda flotante arriba (no abajo)
				command_palette = false, -- true si quieres un menú de comandos tipo VSCode
				long_message_to_split = false,
				inc_rename = false,
				lsp_doc_border = true, -- bordes bonitos en docs de LSP
			},
			-- Ajusta el borde de las ventanas flotantes al palette Everforest
			views = {
				cmdline_popup = {
					position = { row = "30%", col = "50%" },
					size = { width = 60, height = "auto" },
					border = {
						style = "rounded",
						padding = { 0, 1 },
					},
				},
				popupmenu = {
					relative = "editor",
					position = { row = "32%", col = "50%" },
					size = { width = 60, height = 10 },
					border = {
						style = "rounded",
						padding = { 0, 1 },
					},
				},
			},
		},
	},
}
