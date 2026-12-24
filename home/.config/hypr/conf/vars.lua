-- =============================================================================
-- VARIABLES Y PROGRAMAS BASE
-- Centraliza tus aplicaciones principales y la tecla modificadora.
-- =============================================================================

return {
	mainMod = "SUPER",
	terminal = "st-wl",
	fileManager = "thunar",
	commands = "rofi -show run -theme ~/.config/rofi/execCommand.rasi",
	menu = "rofi -show drun -show-icons -theme ~/.config/rofi/launcher.rasi",
	browser = "zen-browser",
	lock = "hyprlock",
	screenshotDir = "$HOME/Pictures/Screenshots",
}
