-- =============================================================================
-- ATAJOS DE TECLADO Y RATON
-- Ver: https://wiki.hypr.land/configuring/core/binds/
-- =============================================================================

local vars = require("conf.vars")
local mainMod = vars.mainMod

-- -----------------------------------------------------------------------------
-- Aplicaciones y control basico (configuracion original)
-- -----------------------------------------------------------------------------
hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd(vars.terminal), { desc = "Abrir terminal" })
hl.bind(mainMod .. " + Q", hl.dsp.window.close(), { desc = "Cerrar ventana activa" })
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd(vars.menu), { desc = "Abrir Lanzador de Aplicaciones" })
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd(vars.commands), { desc = "Ejecutar Comandos Rapidos" })
hl.bind(
	mainMod .. " + Alt + Q",
	hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"),
	{ desc = "Salir de Hyprland" }
)
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(vars.fileManager), { desc = "Abrir gestor de archivos" })
hl.bind(mainMod .. " + S", hl.dsp.window.float({ action = "toggle" }), { desc = "Alternar ventana flotante" })
hl.bind(
	mainMod .. " + W",
	hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/rofi-wallpaper.sh"),
	{ desc = "Cambiar wallpaper (rofi)" }
)
hl.bind(
	mainMod .. " + Z",
	hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/rofi-pdf.sh"),
	{ desc = "Abrir PDF (rofi + zathura)" }
)
hl.bind(mainMod .. " + p", hl.dsp.exec_cmd(vars.lock), { desc = "Bloquear pantalla" })
hl.bind(mainMod .. " + I", hl.dsp.window.pseudo(), { desc = "Alternar modo pseudo-tile" })
hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit"), { desc = "Alternar direccion del split (dwindle)" })

-- -----------------------------------------------------------------------------
-- QoL: Apps rapidas, estado de ventana y recarga
-- -----------------------------------------------------------------------------
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd(vars.browser), { desc = "Abrir navegador" })
hl.bind(mainMod .. " + SHIFT + B", hl.dsp.exec_cmd("pkill -SIGUSR1 waybar"), { desc = "Mostrar/ocultar Waybar" })
hl.bind(
	mainMod .. " + F",
	hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }),
	{ desc = "Pantalla completa" }
)
hl.bind(
	mainMod .. " + SHIFT + F",
	hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }),
	{ desc = "Maximizar respetando barra" }
)
hl.bind(mainMod .. " + C", hl.dsp.window.center(), { desc = "Centrar ventana flotante" })
hl.bind(mainMod .. " + SHIFT + Q", hl.dsp.window.kill(), { desc = "Forzar cierre de ventana" })
hl.bind(mainMod .. " + CTRL + R", hl.dsp.reload_config(), { desc = "Recargar configuracion de Hyprland" })

-- QoL: Grupos / pestanas con la barra Everforest
hl.bind(mainMod .. " + G", hl.dsp.group.toggle(), { desc = "Agrupar/desagrupar ventana en pestanas" })
hl.bind(mainMod .. " + SHIFT + G", hl.dsp.group.lock(), { desc = "Bloquear grupo de pestanas" })
hl.bind(mainMod .. " + ALT + left", hl.dsp.group.prev(), { desc = "Pestana anterior del grupo" })
hl.bind(mainMod .. " + ALT + right", hl.dsp.group.next(), { desc = "Pestana siguiente del grupo" })

-- -----------------------------------------------------------------------------
-- Foco y movimiento de ventanas
-- -----------------------------------------------------------------------------
-- Mover foco (original)
hl.bind(mainMod .. " + H", hl.dsp.focus({ direction = "left" }), { desc = "Foco izquierda" })
hl.bind(mainMod .. " + L", hl.dsp.focus({ direction = "right" }), { desc = "Foco derecha" })
hl.bind(mainMod .. " + K", hl.dsp.focus({ direction = "up" }), { desc = "Foco arriba" })
hl.bind(mainMod .. " + J", hl.dsp.focus({ direction = "down" }), { desc = "Foco abajo" })

-- QoL: Mover ventana activa entre divisiones o monitores
hl.bind(mainMod .. " + SHIFT + H", hl.dsp.window.move({ direction = "left" }), { desc = "Mover ventana izquierda" })
hl.bind(mainMod .. " + SHIFT + L", hl.dsp.window.move({ direction = "right" }), { desc = "Mover ventana derecha" })
hl.bind(mainMod .. " + SHIFT + K", hl.dsp.window.move({ direction = "up" }), { desc = "Mover ventana arriba" })
hl.bind(mainMod .. " + SHIFT + J", hl.dsp.window.move({ direction = "down" }), { desc = "Mover ventana abajo" })

-- QoL: Redimensionar rapido sin entrar en submap
hl.bind(
	mainMod .. " + CTRL + H",
	hl.dsp.window.resize({ x = -30, y = 0, relative = true }),
	{ repeating = true, desc = "Reducir ancho" }
)
hl.bind(
	mainMod .. " + CTRL + L",
	hl.dsp.window.resize({ x = 30, y = 0, relative = true }),
	{ repeating = true, desc = "Aumentar ancho" }
)
hl.bind(
	mainMod .. " + CTRL + K",
	hl.dsp.window.resize({ x = 0, y = -30, relative = true }),
	{ repeating = true, desc = "Reducir alto" }
)
hl.bind(
	mainMod .. " + CTRL + J",
	hl.dsp.window.resize({ x = 0, y = 30, relative = true }),
	{ repeating = true, desc = "Aumentar alto" }
)

-- QoL: Submap dedicado para redimensionar con comodidad (SUPER + R, salir con Esc/Enter)
hl.bind(mainMod .. " + Alt + R", hl.dsp.submap("resize"), { desc = "Modo redimensionar ventanas" })
hl.define_submap("resize", function()
	hl.bind("left", hl.dsp.window.resize({ x = -30, y = 0, relative = true }), { repeating = true })
	hl.bind("right", hl.dsp.window.resize({ x = 30, y = 0, relative = true }), { repeating = true })
	hl.bind("up", hl.dsp.window.resize({ x = 0, y = -30, relative = true }), { repeating = true })
	hl.bind("down", hl.dsp.window.resize({ x = 0, y = 30, relative = true }), { repeating = true })
	hl.bind("H", hl.dsp.window.resize({ x = -30, y = 0, relative = true }), { repeating = true })
	hl.bind("L", hl.dsp.window.resize({ x = 30, y = 0, relative = true }), { repeating = true })
	hl.bind("K", hl.dsp.window.resize({ x = 0, y = -30, relative = true }), { repeating = true })
	hl.bind("J", hl.dsp.window.resize({ x = 0, y = 30, relative = true }), { repeating = true })
	hl.bind("Escape", hl.dsp.submap("reset"))
	hl.bind("Return", hl.dsp.submap("reset"))
end)

-- QoL: Alternar entre ultima ventana / ciclar ventanas del workspace
hl.bind("ALT + Tab", hl.dsp.focus({ last = true }), { desc = "Ir a la ultima ventana" })
hl.bind("ALT + SHIFT + Tab", hl.dsp.window.cycle_next(), { desc = "Ciclar ventanas del workspace" })

-- -----------------------------------------------------------------------------
-- Workspaces y Scratchpad
-- -----------------------------------------------------------------------------
-- Cambiar y mover a workspaces [1..0] (original)
for i = 1, 10 do
	local key = i % 10 -- 10 corresponde a la tecla 0
	hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }), { desc = "Ir al workspace " .. i })
	hl.bind(
		mainMod .. " + SHIFT + " .. key,
		hl.dsp.window.move({ workspace = i }),
		{ desc = "Mover ventana al workspace " .. i }
	)
end

-- QoL: Navegacion rapida entre workspaces con teclado
hl.bind(mainMod .. " + Tab", hl.dsp.focus({ workspace = "previous" }), { desc = "Alternar al workspace anterior" })
hl.bind(mainMod .. " + bracketleft", hl.dsp.focus({ workspace = "e-1" }), { desc = "Workspace existente anterior" })
hl.bind(mainMod .. " + bracketright", hl.dsp.focus({ workspace = "e+1" }), { desc = "Workspace existente siguiente" })

-- Scratchpad (special:magic) (original)
hl.bind(mainMod .. " + V", hl.dsp.workspace.toggle_special("magic"), { desc = "Mostrar/ocultar scratchpad" })
hl.bind(
	mainMod .. " + SHIFT + S",
	hl.dsp.window.move({ workspace = "special:magic" }),
	{ desc = "Enviar ventana al scratchpad" }
)

-- Scroll con raton sobre workspaces (original)
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- Mover/redimensionar con raton (original)
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- -----------------------------------------------------------------------------
-- QoL: Capturas de pantalla (grim + slurp + wl-copy + notify-send)
-- -----------------------------------------------------------------------------
hl.bind(
	"Print",
	hl.dsp.exec_cmd(
		'mkdir -p ~/Pictures/Screenshots && f="$HOME/Pictures/Screenshots/captura_$(date +%Y-%m-%d_%H-%M-%S).png" && g="$(slurp)" && [ -n "$g" ] && grim -g "$g" "$f" && wl-copy < "$f" && notify-send -i "$f" "Captura guardada" "$(basename "$f") (copiada al portapapeles)"'
	),
	{ desc = "Capturar area (guardar y copiar)" }
)

hl.bind(
	"SHIFT + Print",
	hl.dsp.exec_cmd(
		'mkdir -p ~/Pictures/Screenshots && f="$HOME/Pictures/Screenshots/pantalla_$(date +%Y-%m-%d_%H-%M-%S).png" && grim "$f" && wl-copy < "$f" && notify-send -i "$f" "Captura completa" "$(basename "$f") (copiada al portapapeles)"'
	),
	{ desc = "Capturar pantalla completa (guardar y copiar)" }
)

hl.bind(
	"CTRL + Print",
	hl.dsp.exec_cmd(
		'g="$(slurp)" && [ -n "$g" ] && grim -g "$g" - | wl-copy && notify-send "Captura al portapapeles" "Area copiada lista para pegar"'
	),
	{ desc = "Capturar area solo al portapapeles" }
)

-- -----------------------------------------------------------------------------
-- QoL: Control de notificaciones (dunst)
-- -----------------------------------------------------------------------------
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd("dunstctl close"), { desc = "Cerrar notificacion actual" })
hl.bind(mainMod .. " + SHIFT + N", hl.dsp.exec_cmd("dunstctl history-pop"), { desc = "Recuperar ultima notificacion" })
hl.bind(mainMod .. " + CTRL + N", hl.dsp.exec_cmd("dunstctl set-paused toggle"), { desc = "Alternar modo No Molestar" })

-- -----------------------------------------------------------------------------
-- Teclas multimedia y brillo (configuracion original)
-- -----------------------------------------------------------------------------
hl.bind(
	"XF86AudioRaiseVolume",
	hl.dsp.exec_cmd("wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 2%+"),
	{ locked = true, repeating = true, desc = "Subir volumen" }
)
hl.bind(
	"XF86AudioLowerVolume",
	hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 2%-"),
	{ locked = true, repeating = true, desc = "Bajar volumen" }
)
hl.bind(
	"XF86AudioMute",
	hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),
	{ locked = true, repeating = true, desc = "Silenciar audio" }
)
hl.bind(
	"XF86AudioMicMute",
	hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),
	{ locked = true, repeating = true, desc = "Silenciar microfono" }
)
hl.bind(
	mainMod .. " + XF86AudioRaiseVolume",
	hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 2%+"),
	{ locked = true, repeating = true }
)
hl.bind(
	mainMod .. " + XF86AudioLowerVolume",
	hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 2%-"),
	{ locked = true, repeating = true }
)

-- Control multimedia (playerctl)
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })
