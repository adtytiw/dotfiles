-- Local window rules, loaded right after modules/windowrules.lua.

-- · file dialogs (open, save, "where to download") from any app: float them
--   centred at a normal size, instead of tiling into a tall half-screen strip.
hl.window_rule({
    name  = "file-picker",
    match = { class = "^(xdg-desktop-portal-gtk)$" },

    float  = true,
    center = true,
    size   = {1000, 660},
})

-- · ytm-rs draws opaque, so the compositor makes it see-through for the blur,
--   at the same 0.90 as kitty, ZapFast and VS Code. The text fades with it.
hl.window_rule({
    name  = "ytm-rs-glass",
    match = { class = "^(ytm-rs)$" },

    opacity = "0.90 0.90",
})
