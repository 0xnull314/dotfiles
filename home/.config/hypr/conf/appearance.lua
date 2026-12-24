-- =============================================================================
-- APARIENCIA Y COMPORTAMIENTO GENERAL (Tema Everforest Dark #141617)
-- Ver: https://wiki.hypr.land/configuring/core/config-options/
-- =============================================================================

local colors = require("conf.colors")

hl.config({
	general = {
		gaps_in = 4,
		gaps_out = 6,

		border_size = 2,

		col = {
			active_border = colors.border_active,
			inactive_border = colors.border_inactive,
			nogroup_border = colors.border_nogroup,
			nogroup_border_active = colors.border_nogroup_active,
		},

		resize_on_border = false,
		allow_tearing = false,
		layout = "scrolling",

		-- QoL: Acoplamiento magnetico al arrastrar ventanas flotantes
		snap = {
			enabled = true,
			window_gap = 10,
			monitor_gap = 10,
			respect_gaps = true,
		},
	},

	decoration = {
		rounding = 4,
		rounding_power = 2,

		active_opacity = 1.0,
		inactive_opacity = 1.0,

		-- QoL: Oscurece sutilmente el fondo al abrir el scratchpad
		dim_special = 0.35,

		shadow = {
			enabled = true,
			range = 8,
			render_power = 3,
			color = colors.shadow_active,
			color_inactive = colors.shadow_inactive,
		},

		blur = {
			enabled = false,
			size = 4,
			passes = 2,
			new_optimizations = true,
			vibrancy = 0.1696,
			brightness = 0.92,
			contrast = 0.95,
		},
	},

	group = {
		col = {
			border_active = colors.group_border_active,
			border_inactive = colors.group_border_inactive,
			border_locked_active = colors.group_border_locked_active,
			border_locked_inactive = colors.group_border_locked_inactive,
		},

		groupbar = {
			enabled = true,
			font_family = "JetBrainsMono Nerd Font",
			font_size = 11,
			height = 20,
			indicator_height = 2,
			indicator_gap = 2,
			rounding = 4,
			gradients = true,
			gradient_rounding = 4,
			gaps_in = 3,
			gaps_out = 3,
			text_color = colors.groupbar_text_active,
			text_color_inactive = colors.groupbar_text_inactive,
			text_color_locked_active = colors.groupbar_text_locked_active,
			text_color_locked_inactive = colors.groupbar_text_locked_inactive,
			col = {
				active = colors.groupbar_active,
				inactive = colors.groupbar_inactive,
				locked_active = colors.groupbar_locked_active,
				locked_inactive = colors.groupbar_locked_inactive,
			},
		},
	},

	misc = {
		force_default_wallpaper = -1,
		disable_hyprland_logo = false,
		background_color = colors.background,
		splash_font_family = "JetBrainsMono Nerd Font",
		col = {
			splash = colors.splash,
		},

		-- QoL: Despertar pantalla (DPMS) y comportamiento natural de ventanas/foco
		mouse_move_enables_dpms = true,
		key_press_enables_dpms = true,
		focus_on_activate = true,
		close_special_on_empty = true,
		middle_click_paste = true,
	},

	-- Rendimiento: scanout directo en fullscreen cuando aplica
	render = {
		direct_scanout = 2,
	},

	layers = {
		allow_new_top_layers_over_existing_fullscreen = true,
	},

	-- QoL: Oculta el cursor al escribir o tras inactividad
	cursor = {
		hide_on_key_press = true,
		inactive_timeout = 5,
	},

	-- QoL: Alternar al ultimo workspace al repetir SUPER+N y navegar entre fullscreen
	binds = {
		workspace_back_and_forth = true,
		allow_workspace_cycles = true,
		movefocus_cycles_fullscreen = true,
	},
})
