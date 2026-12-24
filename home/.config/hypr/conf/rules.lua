-- =============================================================================
-- REGLAS DE VENTANAS, CAPAS Y WORKSPACES
-- Ver: https://wiki.hypr.land/configuring/core/rules/
-- =============================================================================

-- -----------------------------------------------------------------------------
-- Reglas originales
-- -----------------------------------------------------------------------------
local suppressMaximizeRule = hl.window_rule({
  name           = "suppress-maximize-events",
  match          = { class = ".*" },
  suppress_event = "maximize",
})
-- suppressMaximizeRule:set_enabled(false)

hl.window_rule({
  name     = "fix-xwayland-drags",
  match    = {
    class      = "^$",
    title      = "^$",
    xwayland   = true,
    float      = true,
    fullscreen = false,
    pin        = false,
  },
  no_focus = true,
})

hl.window_rule({
  name  = "move-hyprland-run",
  match = { class = "hyprland-run" },
  move  = "20 monitor_h-120",
  float = true,
})

-- -----------------------------------------------------------------------------
-- QoL: Reglas practicas para dialogos, utilidades y multimedia
-- -----------------------------------------------------------------------------

-- Utilidades del sistema centradas y flotantes
hl.window_rule({
  name   = "float-system-utilities",
  match  = { class = "^(pavucontrol|org\\.pulseaudio\\.pavucontrol|nm-connection-editor|blueman-manager|xdg-desktop-portal-gtk|hyprpolkitagent)$" },
  float  = true,
  center = true,
  size   = { 840, 520 },
})

-- Dialogos comunes de abrir/guardar archivo
hl.window_rule({
  name   = "float-file-dialogs",
  match  = { title = "^(Open File|Open Folder|Save File|Save As|Abrir|Guardar|Select.*|File Upload).*$" },
  float  = true,
  center = true,
  size   = { 900, 560 },
})

-- Operaciones y confirmaciones de Thunar
hl.window_rule({
  name   = "float-thunar-dialogs",
  match  = { class = "^thunar$", title = "^(File Operation Progress|Rename.*|Confirm.*)$" },
  float  = true,
  center = true,
})

-- Picture-in-Picture flotante, fijo y con proporcion bloqueada
hl.window_rule({
  name              = "pip-windows",
  match             = { title = "^(Picture-in-Picture|Picture in picture)$" },
  float             = true,
  pin               = true,
  keep_aspect_ratio = true,
  size              = { 480, 270 },
})

-- Evita suspension/bloqueo automatico mientras haya una app en pantalla completa
hl.window_rule({
  name         = "idle-inhibit-fullscreen",
  match        = { fullscreen = true },
  idle_inhibit = "fullscreen",
})

-- -----------------------------------------------------------------------------
-- Reglas de capas (Layer Rules)
-- -----------------------------------------------------------------------------

-- QoL: Evita que el borde de slurp quede en capturas de pantalla por animacion fadeOut
hl.layer_rule({
  name    = "no-anim-selection",
  match   = { namespace = "^selection$" },
  no_anim = true,
})

-- QoL: Blur sutil para Rofi si usas fondos semitransparentes
hl.layer_rule({
  name         = "rofi-blur",
  match        = { namespace = "^rofi$" },
  blur         = true,
  ignore_alpha = 0.5,
})

-- -----------------------------------------------------------------------------
-- Referencia original: "Smart gaps" / "No gaps when only" (comentado)
-- -----------------------------------------------------------------------------
-- hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0 })
-- hl.workspace_rule({ workspace = "f[1]",   gaps_out = 0, gaps_in = 0 })
-- hl.window_rule({
--     name  = "no-gaps-wtv1",
--     match = { float = false, workspace = "w[tv1]" },
--     border_size = 0,
--     rounding    = 0,
-- })
-- hl.window_rule({
--     name  = "no-gaps-f1",
--     match = { float = false, workspace = "f[1]" },
--     border_size = 0,
--     rounding    = 0,
-- })
