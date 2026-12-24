-- =============================================================================
-- LAYOUTS (DWINDLE / MASTER / SCROLLING)
-- Ver: https://wiki.hypr.land/configuring/layouts/
-- =============================================================================

hl.config({
  dwindle = {
    preserve_split = true,       -- Mantiene la direccion de division al mover ventanas
    smart_resizing = true,       -- Redimensionado inteligente segun posicion del cursor
  },

  master = {
    new_status = "master",
  },

  scrolling = {
    fullscreen_on_one_column = true,                       -- Si hay 1 sola columna, ocupa toda la pantalla
    column_width = 0.75,                                   -- Ancho cómodo por defecto (65% para código/terminal y 35% de vista previa al lado)
    focus_fit_method = 0,                                  -- 0 = centra la columna enfocada; 1 = ajusta al borde
    follow_focus = 1,                                      -- Mueve la cinta al enfocar y siempre al hacer clic
    follow_min_visible = 0.3,                              -- Requiere al menos 40% visible para seguir el foco
    explicit_column_widths = "0.35, 0.5, 0.65, 0.85, 1.0", -- Saltos rápidos de ancho
    wrap_focus = false,                                    -- Evita saltar del final al principio por accidente al navegar
    wrap_swapcol = false,                                  -- Evita dar la vuelta al mover columnas
    direction = "right",                                   -- Nuevas ventanas aparecen a la derecha
  },
})
