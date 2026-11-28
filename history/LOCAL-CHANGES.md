# Local changes, in order

Everything done to this install on 2026-11-26, oldest first. Backups of the
files below are in `~/.local/state/impasto/backups/charcoal-20261126-172352/`.

1. **Charcoal palette** added to `home/.config/quickshell/theme/Palettes.qml`
   (background `#161616`). Copied to `~/.config/quickshell/theme/Palettes.qml`.
   Quickshell hot-reloaded it.
2. **Charcoal Black palette** added beside it, darker. Tuned over several
   rounds: background `#0d0d0d` → `#050505` → `#010101`, surface down to
   `#000000`, text kept the same as Charcoal (`#d8d8d8`, muted `#8a8a8a`).
3. **Charcoal Black accent darkened** to `#5c5c5c` (hover `#8a8a8a`, accent
   text `#f0f0f0`). The terminal and glass ground are the accent × 0.22, so a
   light accent made them grey. Only `Palettes.qml` was touched; no shell code.
4. **Pointer colour set to white**: `cursorColor` in
   `~/.local/state/quickshell/settings.json` from `"palette"` to `"#ffffff"`.
   The shell rebuilt the cursor as `impasto-cursor-69`.
5. **Capitaine cursor** (`capitaine-cursors-light`, already installed) applied
   live with `hyprctl setcursor`, then made 32px instead of 24.
6. **Shake-to-find fix**: the plugin only draws hyprcursor themes, so Capitaine
   was converted with `hyprcursor-util` (needs `xcur2png`, installed by you
   with `sudo pacman -S xcur2png`) into `~/.local/share/icons/capitaine-hypr`.
7. **Made the cursor permanent**, first by editing `modules/env.lua`. That
   edit reloaded Hyprland, and the shell answered the reload by re-applying its
   own `impasto-cursor-70`, so the old pointer came back.
8. **Moved the cursor settings out of the repo** into
   `~/.config/hypr/custom/env.lua` (the override hook `hyprland.lua` loads
   after each module, which `setup update` doesn't touch). `modules/env.lua`
   is back to upstream. Re-applied with `hyprctl setcursor capitaine-hypr 32`.
9. **Smoother magnified cursor**: the converted theme used `resize_algorithm =
   none`, which scales bitmaps without smoothing. Rebuilt as
   `~/.local/share/icons/capitaine-hypr-hd` with `bilinear` (the theme already
   carries sizes up to 144) and pointed `custom/env.lua` at it.
10. **Charcoal Black muted text** raised from `#8a8a8a` to `#b4b4b4`, then to
    `#cccccc`. starship's "white" (user@host) is kitty's `color7`, which the
    shell fills from the palette's `textMuted`; at `#8a8a8a` it read as pale.
11. **Minflair-style control centre and game-mode power profile**: built
    (new `minflair/` folder, a 6-line edit to `shell.qml`, the
    `SUPER + SHIFT + C` bind), then **removed again** at your request. The
    folder, the `shell.qml` edit and `custom/keybinds.lua` are gone.

## Undo
- Palettes: `git checkout home/.config/quickshell/theme/Palettes.qml`, and copy
  the backed-up `Palettes.qml` to `~/.config/quickshell/theme/`.
- Pointer colour: Settings → Input → Palette, or restore `settings.json`.
- Cursor: delete `~/.config/hypr/custom/env.lua`, then
  `hyprctl setcursor impasto-cursor-69 24`. Remove the theme with
  `rm -r ~/.local/share/icons/capitaine-hypr`.

## Heads-up
Upstream updates to `Palettes.qml` or `env.lua` can conflict with these edits.
The shell may also re-apply its own `impasto-cursor` when the palette or cursor
colour changes.

## 2026-11-28
12. **Konsole follows the palette**: `write_konsole_scheme` added to
    `theme_manager.py` (and listed in `PALETTE_WRITERS` under the `terminal`
    target). It writes `~/.local/share/konsole/Impasto.colorscheme` on every
    palette change; the `Impasto.profile` and `DefaultProfile` in `konsolerc`
    are static. Konsole's chrome reads `kdeglobals` via the
    `QT_QPA_PLATFORMTHEME=kde` override in
    `~/.local/share/applications/org.kde.konsole.desktop` (as Dolphin's).
    Backup of the old script: scratchpad `theme_manager.py.bak`. Upstream
    updates to `theme_manager.py` can conflict.
13. **Real KDE colour scheme file**: `write_kde_scheme_file` (called from
    `write_kde_colors` in `theme_manager.py`) writes
    `~/.local/share/color-schemes/Impasto.colors` on every palette change, so
    Plasma/System Settings can select "Impasto" (`plasma-apply-colorscheme
    Impasto`) instead of falling back to Breeze.

---

## Inventory of 2026-11-28 (found by diffing `home/` against the live config)

Three buckets. **A** would be **reverted** by `./setup update` / `sync`
because it exists only in `~/.config` (or `~/.local`). **B** is in the repo
already. **C** is outside impasto altogether, so an update cannot touch it,
but it is not reproducible from this repo either. `hypr/custom/` is never
written by an install, so it counts as safe.

### A. Live-only impasto edits (NOT in `~/impasto/home`)
14. **ZapFast follows the palette**: `write_zapfast_palette` in
    `theme_manager.py` writes `~/.config/zapfast/themes/Impasto.json` on every
    palette change and runs `zapfast reload-themes`; "ZapFast" toggle in
    `settings/AppearanceSection.qml` (target `zapfast`). Palette is built from
    the same GTK grounds, so it matches Nautilus. Pick "Impasto" once in
    ZapFast. In `PALETTE_WRITERS`.
15. **VS Code beside VSCodium**: `theme_manager.py` now writes the Impasto
    theme and settings keys for both `codium` (`~/.vscode-oss`) and `code`
    (`~/.vscode`, `~/.config/Code/User`). The AppearanceSection toggle is
    relabelled "VS Code". VSCodium itself is uninstalled.
16. **GTK3 file-picker polish**: new sections in `build_gtk3_css` (soft buttons,
    no stray white edges, rounded sidebar selection, divider via
    `background-image: none`, flat column headers, `-gtk-icon-style: regular`
    in the sidebar). Written to `~/.config/gtk-3.0/gtk.css`.
17. **Classic layout** (dwindle with `dwindle:force_split = 2`, new window right
    then below, not mouse-following): `compositor.py` (whitelist),
    `CompositorService.qml` (`windowLayouts`, `chooseLayout`), `WindowsSection.qml`,
    `Commands.qml` (`qs ipc call layout set classic`). `SUPER+SHIFT+L` cycles
    dwindle, classic, master, scrolling.
18. **Window rules in `hypr/modules/windowrules.lua`**: `zapfast-glass` and
    `vscode-glass` (opacity 0.90 like kitty, so the blur shows; VS Code's class
    is `com.microsoft.VSCode`), and VS Code added to
    `chromium-touchpad-scroll`. Also your `shelly-float` rule is live-only
    (item 22). **Better home: `hypr/custom/windowrules.lua`.**
19. **Nautilus "Open in Code"**: `.local/share/nautilus-python/extensions/impasto.py`
    ran `codium`, dead after VSCodium; now "Open in Code" runs `code`.

### A2. Live-only edits that are not in the ledger either (yours or earlier)
20. `hypr/modules/keybinds.lua`: `SUPER+SHIFT+1..0` sends the window to the
    workspace **and follows it** (the repo has `SUPER+ALT+N` without
    following); the focus-on-current-monitor call is skipped on a single
    screen.
21. `quickshell/services/MonitorService.qml`: a close scale match counts as the
    same (Hyprland snaps 1.35 to 1.3333), so the rule is not re-applied forever.
22. `hypr/modules/windowrules.lua`: `shelly-float` (Shelly package manager
    window floated and sized).
23. `gtk-3.0/settings.ini` and `gtk-4.0/settings.ini` were replaced by a tool
    such as nwg-look (icon theme `Fluent-green-dark`, cursor `Breeze_Light`,
    font Noto Sans 10, etc.) instead of the repo's seeded file (icon theme
    `impasto`, Adwaita Sans). The GTK3 icon theme is now
    `Fluent-green-dark-colour` (section C).

### A3. Safe in `~/.config/hypr/custom/` (an update never writes there)
- `env.lua`: Capitaine cursor (ledger 7-9).
- `keybinds.lua`: `SUPER+Equal/Minus` resize; **`SUPER+R` hides/shows the bar**
  (shell "zen" mode, same as `SUPER+CTRL+B`).
- `windowrules.lua`: the file-picker rule (float, centre, 1000x660 for
  `xdg-desktop-portal-gtk`).
- `custom.lua`: the seeded personal binds and gestures.

### B. In the repo (git status modified), already installed live
The lock and login screen, the splash removal and the Qt work, with no ledger
entry yet: `lock/LockClock.qml`, `lock/LockSurface.qml`, `services/LockService.qml`,
`services/SettingsService.qml`, `settings/SessionSection.qml`,
`settings/BarSection.qml`, `bar/widgets/WorkspacesWidget.qml`,
`system/usr/share/sddm/themes/impasto/Main.qml` and `components/Clock.qml`,
`setup`, `theme/Palettes.qml` (ledger 1-3). `theme_manager.py` is modified in
the repo (Konsole and KDE scheme, ledger 12-13); the live copy has items 14-16
on top of it.

### C. Outside impasto (an update cannot revert these)
**Packages** installed after the 2026-11-25 17:10 install: `v4l2loopback-dkms`,
`dkms`, `python-mediapipe-bin` and its Python deps (impasto's camera feature),
`xcur2png`, `opencode`, `github-cli`, `android-tools`, `npm` and node bits,
`xprintidle`, `lsof`, `visual-studio-code-bin`, `xdg-terminal-exec`,
`xdg-desktop-portal-gnome` (installed but **unused**, it does not work on
Hyprland), `zapfast-bin`. Removed: `darkly-bin`, `vscodium-bin`,
`zapfast-plus-bin`.

**System files** (root):
- Splash removal: `/etc/default/grub` (no `quiet splash`),
  `/etc/mkinitcpio.conf` (no `plymouth` hook), both changed 2026-11-28 19:30;
  `/etc/plymouth/plymouthd.conf` still says `Theme=impasto`, and the Plymouth
  theme is still installed.
- `/etc/mkinitcpio.d/linux-cachyos*.preset`, `/etc/default/scx`,
  `/etc/btrfs-assistant.conf`, `/etc/shellybuild.conf`, `/etc/ufw/user*.rules`:
  changed by tools or by you, not impasto.
- Impasto's own (from `./setup`, tracked): `/etc/*/impasto*`, sddm, logind,
  udev, pam `impasto-face`, plus `impasto-camera` (modprobe and modules-load).

**Desktop settings:**
- gsettings: icon theme `Fluent-green-dark-colour`, cursor
  `capitaine-cursors-light` 32, default terminal `kitty -e`, GTK theme
  `Adwaita-dark`, font Noto Sans 10.
- `~/.config/xdg-desktop-portal/{portals,hyprland-portals}.conf`:
  `FileChooser = gtk` (was `kde;gtk`; backups `*.bak-kde`).
- `~/.config/xdg-terminals.list` (`kitty.desktop`) and `TerminalApplication=kitty`
  in `kdeglobals`: **terminal apps (nvim from Nautilus) open in kitty**, not
  Konsole, because GLib tries `xdg-terminal-exec` first.
- `~/.local/share/icons/Fluent-green-dark-colour`: Fluent with its coloured
  scalable place and file icons at every size, so the picker has no outline
  folders. Also `Fluent-*` (your themes), `capitaine-hypr(-hd)`.
- Qt and KDE: `qt6ct.conf` (Fusion, Impasto colours), `~/.config/dolphin-impasto/places.qss`
  and a Dolphin and Konsole launcher override in `~/.local/share/applications`
  (`QT_QPA_PLATFORMTHEME=kde`), `Impasto.colors`, `Impasto.colorscheme` and
  `Impasto.profile`.
- Apps: `~/.config/zapfast` (settings: no chat doodle, English, theme
  `Impasto.json`), `~/.config/Code` (settings migrated from VSCodium).
- Desktop entries in `~/.local/share/applications`: `arch-update`, `btop`
  (both `kitty -e`), `claude-code-url-handler`.

### Unknown, please confirm
- `~/.config/systemd/user/phonebox.service` and `~/.local/share/PhoneBox`
  (a desk panel for an Android phone): yours?
- Shelly (package manager), `btrfs-assistant`, the ufw rules, `scx`, Flatpak
  apps and Brave: which of these did you set up on purpose?
- `xdg-desktop-portal-gnome`: remove it? (`sudo pacman -Rns xdg-desktop-portal-gnome`)

### Would be reverted by an update (the short list)
Items 14-19, and the live-only parts of 20-23. Fix: copy those files into
`~/impasto/home/...` (or move the Hyprland ones into `hypr/custom/`) and add
them to this ledger, before running `./setup update`.

### 2026-11-28, later: synced into the repo
Items 14-23 (section A and A2 above) were **copied into `home/`**; the repo and
the live config now have 0 differing files. The repo's previous versions are in
`~/.local/state/impasto/backups/repo-before-local-sync-*`. Nothing is
committed. The personal Hyprland files and the outside-impasto settings are
copied under `local/`; see **`local/README.md`** for the map, the update
checklist and `local/apply-outside.sh`.
