-- =============================================================================
-- PALETA EVERFOREST DARK (Base #141617)
-- Alineada con tus configuraciones de Rofi, Dunst, Zathura y Yazi.
-- =============================================================================

local function rgba(hex, alpha)
    return "rgba(" .. hex .. (alpha or "ff") .. ")"
end

local p = {
    -- Fondos base (anclados en #141617)
    bg_dim = "0e1011", -- Sombra y profundidad extra
    bg0    = "141617", -- Fondo principal
    bg1    = "1e2326", -- Superficie secundaria
    bg2    = "2d353b", -- Superficie elevada / frame
    bg3    = "2e383c", -- Bordes inactivos / separadores
    bg4    = "3c4841", -- Tinte verde-grisaceo sutil
    bg5    = "4f5b58", -- Gris verdoso medio

    -- Texto (Everforest Dark)
    fg     = "d3c6aa", -- Texto principal
    grey0  = "7a8478", -- Texto apagado / secundario
    grey1  = "859289",
    grey2  = "9da9a0",

    -- Colores normales de Everforest Dark
    red    = "e67e80",
    orange = "e69875",
    yellow = "dbbc7f",
    green  = "a7c080",
    aqua   = "83c092",
    blue   = "7fbbb3",
    purple = "d699b6",
}

return {
    hex  = p,
    rgba = rgba,

    -- Bordes de ventanas
    border_active = {
        colors = { rgba(p.green, "ee"), rgba(p.aqua, "ee"), rgba(p.blue, "ee") },
        angle  = 45,
    },
    border_inactive        = rgba(p.bg3, "cc"),
    border_nogroup         = rgba(p.bg2, "cc"),
    border_nogroup_active  = {
        colors = { rgba(p.yellow, "ee"), rgba(p.orange, "ee") },
        angle  = 45,
    },

    -- Grupos (pestanas) y groupbar
    group_border_active          = { colors = { rgba(p.green, "ee"), rgba(p.aqua, "ee") }, angle = 45 },
    group_border_inactive        = rgba(p.bg3, "cc"),
    group_border_locked_active   = rgba(p.orange, "ee"),
    group_border_locked_inactive = rgba(p.bg2, "cc"),

    groupbar_active               = rgba(p.green, "f0"),
    groupbar_inactive             = rgba(p.bg0, "eb"),
    groupbar_locked_active        = rgba(p.yellow, "f0"),
    groupbar_locked_inactive      = rgba(p.bg1, "eb"),
    groupbar_text_active          = rgba(p.bg0, "ff"),
    groupbar_text_inactive        = rgba(p.grey0, "ff"),
    groupbar_text_locked_active   = rgba(p.bg0, "ff"),
    groupbar_text_locked_inactive = rgba(p.orange, "ff"),

    -- Sombras y superficies del compositor
    shadow_active   = rgba(p.bg_dim, "e6"),
    shadow_inactive = rgba(p.bg_dim, "99"),
    background      = rgba(p.bg0, "ff"),
    splash          = rgba(p.fg, "cc"),
}
