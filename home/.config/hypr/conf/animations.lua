-- =============================================================================
-- ANIMACIONES Y CURVAS
-- Ver: https://wiki.hypr.land/configuring/core/animations/
-- =============================================================================

hl.config({
	animations = {
		enabled = true,
	},
})

-- Curvas
hl.curve("bounce", { type = "spring", mass = 1, stiffness = 220, damping = 24 })
hl.curve("out", { type = "bezier", points = { { 0.16, 1 }, { 0.3, 1 } } })

-- Base
hl.animation({ leaf = "global", enabled = true, speed = 8, bezier = "out" })

-- Ventanas
hl.animation({ leaf = "windows", enabled = true, speed = 4.4, spring = "bounce" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 4.2, spring = "bounce", style = "popin 95%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 2.2, bezier = "out", style = "popin 98%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 3.8, bezier = "out" })

-- Sin fades
hl.animation({ leaf = "fade", enabled = false })
hl.animation({ leaf = "fadeIn", enabled = false })
hl.animation({ leaf = "fadeOut", enabled = false })
hl.animation({ leaf = "fadeSwitch", enabled = false })
hl.animation({ leaf = "fadeShadow", enabled = false })
hl.animation({ leaf = "fadeDim", enabled = false })
hl.animation({ leaf = "fadeLayers", enabled = false })
hl.animation({ leaf = "fadeLayersIn", enabled = false })
hl.animation({ leaf = "fadeLayersOut", enabled = false })

-- Bordes desactivados
hl.animation({ leaf = "border", enabled = false })
hl.animation({ leaf = "borderangle", enabled = false })

-- Capas/overlays: entrada con rebote suave, salida simple
hl.animation({ leaf = "layers", enabled = true, speed = 3.2, bezier = "out" })
hl.animation({ leaf = "layersIn", enabled = true, speed = 3.0, spring = "bounce", style = "slide" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 1.8, bezier = "out", style = "slide" })

-- Workspaces: slide con rebote suave (sin fade)
hl.animation({ leaf = "workspaces", enabled = true, speed = 3.0, spring = "bounce", style = "slide" })
hl.animation({ leaf = "workspacesIn", enabled = true, speed = 2.8, spring = "bounce", style = "slide" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 2.8, spring = "bounce", style = "slide" })

-- Misc
hl.animation({ leaf = "zoomFactor", enabled = true, speed = 4.5, spring = "bounce" })
