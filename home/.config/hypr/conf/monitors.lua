-- =============================================================================
-- MONITORES
-- Ver: https://wiki.hypr.land/configuring/core/monitors/
-- =============================================================================

-- Monitor principal (configuracion original)
hl.monitor({
    output   = "eDP-1",
    mode     = "1366x768@60",
    position = "0x0",
    scale    = 1,
})

-- QoL: Respaldo automatico para cualquier monitor externo conectado (HDMI/DP)
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = 1,
})
