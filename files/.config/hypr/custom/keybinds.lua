-- Local override, loaded right after modules/keybinds.lua.
-- Resize the focused window's width in small steps (hold to keep going).
hl.bind("SUPER + Equal", hl.dsp.window.resize({ x =  40, y = 0, relative = true }), { repeating = true, description = "Windows: Make the window wider" })
hl.bind("SUPER + Minus", hl.dsp.window.resize({ x = -40, y = 0, relative = true }), { repeating = true, description = "Windows: Make the window narrower" })
-- Hide or show the top bar (the shell's zen mode), to get its space back.
hl.bind("SUPER + R", hl.dsp.global("quickshell:zen"), { description = "Shell · Hide or show the bar" })
-- Turn the blur look (blur, translucent windows, kitty opacity) off or on.
hl.bind("SUPER + SHIFT + B", hl.dsp.global("quickshell:blur"), { description = "Shell: Blur off or on" })
