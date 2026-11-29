# Change log

Newest at the bottom. Add a line with: `local/sync.sh note "what and why"`.
Older history: `history/LOCAL-CHANGES.md` (items 1-23 and the 2026-11-28 inventory).

- 2026-11-28 21:00  Created this folder as its own git repo: sync.sh, tracked.txt, files/ mirror of 30 edited files, AGENTS.md rules for future agents. impasto's own git ignores it.
- 2026-11-28 21:08  AGENTS.md now has the full workflow and a where-things-go table; added sync.sh done; global pointers for Claude Code and OpenCode are tracked
- 2026-11-28 21:10  CLAUDE.md: add a fallback telling the agent to read AGENTS.md if the @import did not load it
- 2026-11-28 21:12  Removed apply-outside.sh: its hard-coded values could drift. The non-file settings are now written out in README.md (Rebuilding the non-file settings), with a rule to update them when they change
- 2026-11-28 21:15  AGENTS.md: the repo now has a private GitHub remote; agents commit locally but push only when asked
- 2026-11-28 21:22  Track the current wallpaper (daniel-j-schwarz-ZeGQ22v9Zhk-unsplash.jpg): it is the desktop wallpaper and the source of the login-screen background, and was in no other repo
- 2026-11-28 21:25  Add NOTICE.md and the GPL-3.0 text: files derived from impasto stay GPL-3.0, wallpaper credit
- 2026-11-28 21:25  Moved the remote: this repo now pushes to the user's public adtytiw/dotfiles on branch impasto (not a separate private repo). Commits are authored with the GitHub noreply address; AGENTS.md says so
- 2026-11-28 21:36  README: added desktop screenshot (screenshots/desktop.jpg, 2026-11-28) at the top
- 2026-11-28 21:40  Removed PhoneBox agent (phonebox.service + ~/.local/share/PhoneBox, backed up) to save ~240 MB RAM; stopped the opencode background server
- 2026-11-29 18:34  ytm-rs follows the active impasto theme: theme_manager.py writes ~/.local/share/ytm-rs/theme.conf (accent, text tones, surface, menu; no background so album art stays) on every palette push; new 'ytm-rs' toggle in Settings > Appearance targets
- 2026-11-29 18:36  ytm-rs theme.conf now sets background (flat window ground, matching GTK/ZapFast): without it pages used album art and did not match; verified by screenshot
- 2026-11-29 18:42  Window rule: ytm-rs gets the same 0.90 opacity as kitty/ZapFast/VS Code so the compositor blur shows through (custom/windowrules.lua)
- 2026-11-29 18:44  SUPER+SHIFT+B toggles the whole blur look: ~/.local/bin/blur-toggle (compositor blur off, ytm-rs/ZapFast/VS Code opacity rules overridden to opaque via a flag in XDG_RUNTIME_DIR, kitty opacity 1). Shell re-pushes blur after a reload, so the script sets it after a 1.2s wait
- 2026-11-29 18:46  Game mode now also makes windows opaque: CompositorService calls blur-toggle on/off when game mode changes (blur-toggle takes an on/off argument). Before, game mode killed blur but left the 0.90 see-through windows
- 2026-11-29 18:48  Blur toggle now reports on the notch like game mode (shell.qml GlobalShortcut 'blur' runs blur-toggle and shows the OSD; no desktop notification). SUPER+SHIFT+B -> quickshell:blur. Game mode change reverted: CompositorService.qml is back to the original
- 2026-11-29 18:52  Settings > Windows > Depth: 'Blur look' toggle (same as SUPER+SHIFT+B, shows the key). Custom binds (wider, narrower, blur) now use the 'Category: Action' description form so they list under Yours in the SUPER+H help; the bar-hide bind stays impasto's
- 2026-11-29 18:53  Hide/show bar bind (SUPER+R) described as 'Shell: Hide or show the bar' so it lists under Yours in the SUPER+H help (impasto's own SUPER+CTRL+B stays on the impasto tab)
- 2026-11-29 22:36  Obsidian follows the palette: theme_manager.py writes an impasto.css snippet into every vault's .obsidian/snippets (base ramp, hues, accent from the active palette), enables it once in appearance.json, repaints live after one restart. New 'Obsidian' toggle in Settings > Appearance, 0.90 glass window rule for md.obsidian.Obsidian (also in the SUPER+SHIFT+B opaque list). README row + obsidian added to Packages
- 2026-11-29 22:56  Bar: in notch mode the side capsules (spread/grouped) sit 3px lower than the island's centre line (Bar.qml sideDrop), since half a margin from the top edge looked cramped next to the notch. One-capsule and bezel styles unchanged
- 2026-11-29 23:04  Tray: ZapFast's icon (a solid white disc, a blob on the bar) is drawn as a white speech-bubble outline. TrayIcon takes the tray item's id and has a per-app outline SVG (components/tray-icons/zapfast.svg); bar tray and tray menu panel pass the id
- 2026-11-29 23:06  Bar chips: icons drawn in the Nerd Font Propo cut instead of Mono (ChipFace glyphFont). Mono squeezed wide glyphs (wifi, volume, cpu, package) into a 7px cell, 2/3 the size of the narrow tall ones (bluetooth, battery); now all ~10-13px
- 2026-11-29 23:10  AGENTS.md: new section 'Following upstream impasto'. Setup is pinned to 311b808; no setup update/pull to catch up. When the user wants to update from upstream, fork first (ask before creating anything public), rebase edits onto the fork, never touch the uncommitted edits in ~/impasto
- 2026-11-30 00:26  Bar: side capsules in notch mode drop 4px (was 3), sideDrop in Bar.qml
