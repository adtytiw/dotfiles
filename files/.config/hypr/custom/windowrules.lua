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

-- · Obsidian draws opaque too (class md.obsidian.Obsidian): same glass.
hl.window_rule({
    name  = "obsidian-glass",
    match = { class = "^(md\\.obsidian\\.Obsidian)$" },

    opacity = "0.90 0.90",
})

-- · Blur toggle (SUPER + SHIFT + B): while the flag file exists the windows
--   above go back to fully opaque, since see-through without blur is a mess.
--   Later rules win, so these override the 0.90 ones.
local blur_flag = io.open(os.getenv("XDG_RUNTIME_DIR") .. "/impasto-blur-off", "r")
if blur_flag then
    blur_flag:close()
    hl.window_rule({
        name  = "blur-off-opaque",
        match = { class = "^(zapfast|ytm-rs|code|Code|code-oss|VSCodium|com\\.microsoft\\.VSCode|md\\.obsidian\\.Obsidian)$" },

        opacity = "1.0 1.0",
    })
end
