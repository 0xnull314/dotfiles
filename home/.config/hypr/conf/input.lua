-- =============================================================================
-- ENTRADA, GESTOS Y DISPOSITIVOS
-- Ver: https://wiki.hypr.land/configuring/core/input/
-- =============================================================================

hl.config({
    input = {
        kb_layout  = "us",
        kb_variant = "intl",
        kb_model   = "",
        kb_options = "",
        kb_rules   = "",

        -- QoL: Repeticion de teclado mas agil para terminal y editor
        repeat_rate  = 40,
        repeat_delay = 300,

        follow_mouse = 1,
        sensitivity  = 0.4, -- -1.0 a 1.0

        touchpad = {
            natural_scroll       = false,
            disable_while_typing = true,
            tap_to_click         = true,
            tap_and_drag         = true,
        },
    },
})

-- Gesto tactil original: 3 dedos horizontal para cambiar de workspace
hl.gesture({
    fingers   = 3,
    direction = "horizontal",
    action    = "workspace",
})

-- Configuracion por dispositivo (ejemplo original)
hl.device({
    name        = "epic-mouse-v1",
    sensitivity = -0.5,
})
