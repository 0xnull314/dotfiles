-- =============================================================================
-- AUTOARRANQUE DE SERVICIOS Y APLICACIONES
-- Ver: https://wiki.hypr.land/configuring/core/autostart/
-- =============================================================================

hl.on("hyprland.start", function()
	-- QoL: Exporta variables de Wayland a D-Bus (portales, capturas y GTK)
	hl.exec_cmd(
		"dbus-update-activation-environment --systemd --all >/dev/null 2>&1 || dbus-update-activation-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP"
	)

	-- QoL: Agente Polkit para dialogos de autenticacion grafica (evita duplicados)
	hl.exec_cmd("pgrep -af 'hyprpolkitagent' >/dev/null || /usr/lib/hyprpolkitagent/hyprpolkitagent")

	-- QoL: Stack de audio (PipeWire + WirePlumber + pipewire-pulse)
	hl.exec_cmd("%HOME%/.config/hypr/scripts/audio.sh")

	-- QoL: Iniciar Waybar
	hl.exec_cmd("pgrep -x waybar >/dev/null || waybar")

	-- QoL: Asegura que dunst este corriendo sin duplicarlo
	hl.exec_cmd("pgrep -x dunst >/dev/null || dunst")

	-- Applets/tray: evitar procesos duplicados al recargar
	hl.exec_cmd("pgrep -x nm-applet >/dev/null || nm-applet")
	-- Bluetooth: applet en el tray (requiere blueman). El icono nativo de Waybar funciona sin esto.
	hl.exec_cmd("command -v blueman-applet >/dev/null 2>&1 && (pgrep -x blueman-applet >/dev/null || blueman-applet)")
	hl.exec_cmd("pgrep -x nwg-dock-hyprland >/dev/null || nwg-dock-hyprland -p bottom -i 30 -mb 4 -nolauncher -x")
	hl.exec_cmd("pgrep -x awww-daemon >/dev/null || awww-daemon")
	hl.exec_cmd("brightnessctl -d intel_backlight s 50%")

	-- QoL opcional (descomenta cuando instales estas herramientas):
	-- hl.exec_cmd("pgrep -af 'wl-paste --type text --watch cliphist store' >/dev/null || wl-paste --type text --watch cliphist store")
	-- hl.exec_cmd("pgrep -af 'wl-paste --type image --watch cliphist store' >/dev/null || wl-paste --type image --watch cliphist store")
	-- hl.exec_cmd("pgrep -x hypridle >/dev/null || hypridle")
end)
