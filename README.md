# My impasto, and everything around it

![My impasto desktop, 2026-11-28](screenshots/desktop.jpg)

This folder documents what I changed on top of upstream
[impasto](https://github.com/andreumassanet/impasto), why, where each change
lives, and how to keep it through an update. The chronological ledger is
[`../LOCAL-CHANGES.md`](../LOCAL-CHANGES.md); this file is the map.

Machine: CachyOS, Hyprland 0.57, Quickshell, Charcoal Black palette
(`theme/Palettes.qml`). Last full audit: **2026-11-28**.

## The short version

- Everything impasto-related that I edited by hand is **inside this repo's
  `home/` tree** (and `system/`), so `./setup update` keeps it (see
  [Updating safely](#updating-safely)). On 2026-11-28 the repo and the live
  config were compared and had **0 differing files**.
- Personal Hyprland files live in `~/.config/hypr/custom/`, which `./setup`
  never writes. Copies are in `files/.config/hypr/custom/`.
- Things that are **not** impasto (packages, portal config, icon themes,
  gsettings, app configs) are listed below. `sync.sh restore` brings the files
  back; the few settings that are not files are written out under
  [Rebuilding the non-file settings](#rebuilding-the-non-file-settings).
- **This folder is its own git repo**, separate from impasto's, and holds a
  copy of every file I edited (`files/`, 30 of them). `AGENTS.md` tells any
  future Claude or other agent the rules. See [How to keep this
  up to date](#how-to-keep-this-up-to-date).

## What I added or changed

### The shell and theming (in `home/`, tracked)

| What | Where | Notes |
|---|---|---|
| **ZapFast follows the palette** | `quickshell/scripts/theme_manager.py` (`write_zapfast_palette`), toggle in `settings/AppearanceSection.qml` | Writes `~/.config/zapfast/themes/Impasto.json` on every palette change and runs `zapfast reload-themes`. Pick **Impasto** once in ZapFast > Settings > Appearance. Built from the same GTK grounds, so it matches Nautilus. Build the palette from the *active* theme, never from `dynamic-colors.json` (stale, it gave an olive palette). |
| **Obsidian follows the palette** | `theme_manager.py` (`build_obsidian_css`, `write_obsidian_css`), toggle in `settings/AppearanceSection.qml`, glass rule in `hypr/custom/windowrules.lua` | Writes a CSS snippet `impasto.css` into `.obsidian/snippets/` of every vault listed in `~/.config/obsidian/obsidian.json` (it redefines `--color-base-*`, hues and accent). The first write also ticks it in the vault's `appearance.json`; Obsidian only reads that at start, so restart it once. After that it repaints live. Class is `md.obsidian.Obsidian`; 0.90 opacity like the other glass apps. The snippet lives in the vault's `.obsidian/`, which the notes repo ignores. |
| **ZapFast tray icon as an outline** | `quickshell/components/TrayIcon.qml` (`outlines`), `components/tray-icons/zapfast.svg`, `bar/widgets/TrayWidget.qml`, `bar/island/TrayMenuPanel.qml` | ZapFast sends only a 64x64 pixmap, a solid white disc with the bubble cut out, which shows as a white blob on the bar. `TrayIcon` takes the item's id (`zapfast`) and draws the bubble as a white outline instead. Add another app by dropping an SVG in `tray-icons/` and one line in `outlines`. Needs `qs kill && qs -d` after changing an SVG (Qt caches it). |
| **Bar icons at one size** | `quickshell/bar/modules/ChipFace.qml` (`glyphFont`) | The bar's icons are Nerd Font glyphs. The "Nerd Font Mono" cut squeezes each into one narrow cell, so wide ones (wifi, speaker, chip, package) came out about two thirds the size of narrow tall ones (bluetooth, battery). Chips now use the same font's "Propo" cut (each icon at its own width), derived from the shell's mono font; falls back to the mono one if there is no Propo cut. Only the bar chips; the island and panels still use the mono font. |
| **VS Code beside VSCodium** | `theme_manager.py` (`EDITOR_EXTENSION_DIRS`, `EDITOR_SETTINGS_FILES`) | Theme extension goes to `~/.vscode/extensions/impasto` for Microsoft's `code` and `~/.vscode-oss/...` for `codium`. Toggle is labelled "VS Code". After a theme change run *Developer: Reload Window*. |
| **GTK3 file picker polish** | `theme_manager.py` (`build_gtk3_css`), written to `~/.config/gtk-3.0/gtk.css` | Soft buttons, no stray white edges, rounded sidebar selection, divider fix (`background-image: none`), flat column headers, colour sidebar icons (`-gtk-icon-style: regular`). |
| **Classic layout** | `scripts/compositor.py`, `services/CompositorService.qml`, `settings/WindowsSection.qml`, `Commands.qml` | Dwindle with `dwindle:force_split = 2`: a new window opens to the right, then below, instead of following the mouse. `SUPER+SHIFT+L` cycles dwindle, classic, master, scrolling. `qs ipc call layout set classic`. |
| **Monitor scale fix** | `services/MonitorService.qml` | A close scale match counts as equal (Hyprland snaps 1.35 to 1.3333), so the rule is not re-applied forever. |
| **Workspace keys** | `hypr/modules/keybinds.lua` | `SUPER+SHIFT+1..0` sends the window to the workspace and follows it. Skips the on-current-monitor focus call on a single screen. |
| **Window rules** | `hypr/modules/windowrules.lua` | `zapfast-glass` and `vscode-glass` (0.90 opacity, so the blur shows; VS Code's class is `com.microsoft.VSCode`), VS Code in the touchpad-scroll rule, and `shelly-float`. |
| **Nautilus "Open in Code"** | `.local/share/nautilus-python/extensions/impasto.py` | Right-click a folder, a file or empty space. Used to run `codium`. |
| **GTK settings** | `gtk-3.0/settings.ini`, `gtk-4.0/settings.ini` | Icon theme `Fluent-green-dark(-colour)`, cursor `Breeze_Light`, Noto Sans 10. These replace the seeded files (icon theme `impasto`). |
| **Lock, login, splash, Qt/KDE** | `quickshell/lock/*`, `services/LockService.qml`, `settings/SessionSection.qml`, `settings/BarSection.qml`, `bar/widgets/WorkspacesWidget.qml`, `system/usr/share/sddm/themes/impasto/*`, `setup`, `theme/Palettes.qml`, Konsole/KDE scheme in `theme_manager.py` | Modified in git (see `git status`); not yet described item by item in the ledger. |

### Personal Hyprland files (`~/.config/hypr/custom/`, update-safe)

| File | What it does |
|---|---|
| `env.lua` | Capitaine pointer at 32px (`capitaine-hypr-hd`, `capitaine-cursors-light`). |
| `keybinds.lua` | `SUPER+=` / `SUPER+-` resize the window width; **`SUPER+R`** hides or shows the top bar (zen mode, same as `SUPER+CTRL+B`). |
| `windowrules.lua` | File dialogs (`xdg-desktop-portal-gtk`) float, centre, 1000x660. |

Copies: `files/.config/hypr/custom/`. Restore with `sync.sh restore`.

## Outside impasto

`./setup` does not install or track any of this.

| What | Where | Why |
|---|---|---|
| File-picker backend | `~/.config/xdg-desktop-portal/{portals,hyprland-portals}.conf` -> `FileChooser = gtk` | Was `kde;gtk`, the Dolphin picker. Copies in `files/.config/xdg-desktop-portal/`. |
| Terminal apps open in kitty | `~/.config/xdg-terminals.list` (`kitty.desktop`), `TerminalApplication=kitty` in `kdeglobals`, gsettings default terminal `kitty -e`, package `xdg-terminal-exec` | GLib tries `xdg-terminal-exec` first, then a built-in list that ends at Konsole. Without the package, nvim from Nautilus opened in Konsole. |
| Colour icons in pickers | `~/.local/share/icons/Fluent-green-dark-colour` (symlinks to Fluent's `scalable/places,mimetypes,devices`), set in `gtk-3.0/settings.ini` **and** `gsettings ... icon-theme` | Fluent's 16/22/24px icons are outline style; only `scalable/` is coloured. GTK on Wayland reads gsettings before `settings.ini`. Index copy in `files/.local/share/icons/Fluent-green-dark-colour/`. |
| ZapFast | `~/.config/zapfast/settings.json`: `show_wallpaper: false`, `interface_language: "en"`, `custom_theme: "Impasto.json"` | Plain chat background, English, themed. Edit only with ZapFast closed (`zapfast quit`); it rewrites the file on exit. |
| VS Code | `~/.config/Code/User/settings.json` (migrated from VSCodium) | Microsoft's build; Copilot Chat is built in, just sign in. |
| Dolphin and Konsole launchers | `~/.local/share/applications/org.kde.{dolphin,konsole}.desktop` | `QT_QPA_PLATFORMTHEME=kde`, Dolphin with `places.qss`. |
| Qt | `~/.config/qt6ct/qt6ct.conf`, `~/.config/dolphin-impasto/`, `~/.local/share/color-schemes/Impasto.colors`, `~/.local/share/konsole/Impasto.*` | Fusion style, Impasto colours. Most are regenerated by the palette push. |

### System files (need root, **not** automated)

- **No boot splash:** `/etc/default/grub` has no `quiet splash`, and
  `/etc/mkinitcpio.conf` has no `plymouth` hook (changed 2026-11-28). The
  impasto drop-ins `/etc/default/grub.d/impasto.cfg` and
  `/etc/mkinitcpio.conf.d/impasto.conf` were deleted. `./setup` keeps deleted
  files deleted, and the `splash` extra is already marked done, so an update
  will not bring it back. `--restore` or `./setup splash` would.
- Other root files changed by tools or by hand: `/etc/ufw/user*.rules`,
  `/etc/default/scx`, `/etc/btrfs-assistant.conf`, `/etc/shellybuild.conf`,
  `/etc/mkinitcpio.d/*.preset`.

### Packages added after the install

```
paru -S --needed github-cli opencode android-tools xcur2png xprintidle lsof \
     npm xdg-terminal-exec zapfast-bin visual-studio-code-bin obsidian
```

Also pulled in by impasto's camera feature: `dkms`, `v4l2loopback-dkms`,
`python-mediapipe-bin` and its Python deps. Removed on purpose: `darkly-bin`,
`vscodium-bin`, `zapfast-plus-bin`. `xdg-desktop-portal-gnome` is installed but
**unused** (it only exposes Settings on Hyprland, so it cannot provide a file
picker); remove it with `sudo pacman -Rns xdg-desktop-portal-gnome`.

## Updating safely

How `./setup update` treats files (from the script's own rules):

1. It records a hash of every file it installs.
2. A file **you edited** is kept. If upstream changed it too, the new version
   is written beside it as `<file>.new` and nothing is overwritten. Merge by
   hand.
3. A file **you deleted** stays deleted until `--restore`.
4. `~/.config/hypr/custom/` and anything it never installed are not touched.
5. `./setup update` is `git pull` plus install, so commit or stash your repo
   edits first or the pull can stop on a conflict.

Checklist:

```
cd ~/impasto
git status                  # commit or stash local edits first
./setup files list          # which installed files differ from what it installed
./setup update
find ~/.config ~/.local/share/nautilus-python -name '*.new'   # upstream changes waiting for a merge
```

Do not run `./setup update --restore` or `./setup files reset` unless you mean
to throw my edits away.

`./setup files list` compares the live files with what `./setup` last
installed, so it keeps listing my edits until `./setup sync --shell-only`
refreshes its records. The repo and the live files are identical, so that
should only update the records; check the output before relying on it.

## How to keep this up to date

This folder is a git repo of its own (`git -C ~/impasto/local log`). impasto's
git ignores it (`.git/info/exclude`), so `./setup update` and `git pull` never
touch it.

```
local/sync.sh status          # is everything I edited saved? (run this first)
local/sync.sh track <path>    # a new file I edited: start tracking it
local/sync.sh save            # copy the live files into files/
local/sync.sh note "what and why"
git -C ~/impasto/local add -A && git -C ~/impasto/local commit -m "..."
```

After a bad update or a mistake, `local/sync.sh restore --dry-run` shows what
would be put back, and `restore` does it, saving any file it replaces under
`~/.local/state/impasto/backups/local-restore-*`.

`sync.sh` refuses credentials (`gh`, browser profiles, `.ssh`, tokens, wallets,
`accounts.json`) and anything outside `$HOME`.

**For Claude or any other agent:** read [`AGENTS.md`](AGENTS.md) first. It holds
the rules (back up, track, note, never run `./setup update`, no credentials, no
sudo) and the traps already hit. A Claude Code session opened in this folder
loads it automatically through `CLAUDE.md`; sessions opened elsewhere are
pointed here by `~/.claude/CLAUDE.md`.

### Rebuilding the non-file settings

These are not files, so `sync.sh` cannot copy them. They are written out here
**by hand, as of 2026-11-28**: a reference for a rebuild, not something that
runs by itself. Check the current values first (`gsettings get <schema> <key>`)
and **update this block whenever one of them changes**.

```
# colour icon theme: Fluent's coloured scalable icons at every size
T=~/.local/share/icons/Fluent-green-dark-colour
mkdir -p $T/scalable
for k in places mimetypes devices; do
  ln -s ~/.local/share/icons/Fluent-green-dark/scalable/$k $T/scalable/$k
done
local/sync.sh restore .local/share/icons/Fluent-green-dark-colour/index.theme
gtk-update-icon-cache -f -t $T

# desktop settings
gsettings set org.gnome.desktop.interface icon-theme 'Fluent-green-dark-colour'
gsettings set org.gnome.desktop.default-applications.terminal exec 'kitty'
gsettings set org.gnome.desktop.default-applications.terminal exec-arg '-e'
kwriteconfig6 --file kdeglobals --group General --key TerminalApplication kitty
kwriteconfig6 --file kdeglobals --group General --key TerminalService kitty.desktop

# so the file picker reads its config
systemctl --user restart xdg-desktop-portal xdg-desktop-portal-gtk
```

## Gotchas

- **Blank icon in the bar after installing an app:** the running shell keeps a
  stale icon lookup. `qs kill && qs -d` clears it.
- **ZapFast not matching:** pick *Impasto* in its settings once. Its palette
  must come from the active theme.
- **Blur on Electron or egui apps** needs a Hyprland opacity rule; the app
  itself draws opaque.
- **A new window class is not always the old one.** VS Code's is
  `com.microsoft.VSCode`, not `code`. Check with `hyprctl clients`.
- **File dialogs:** test by calling the real portal
  (`gdbus call --session --dest org.freedesktop.portal.Desktop --object-path
  /org/freedesktop/portal/desktop --method
  org.freedesktop.portal.FileChooser.OpenFile "" "Open Folder" "{'directory': <true>}"`),
  then `systemctl --user restart xdg-desktop-portal-gtk`.
- `xdg-desktop-portal-gnome` cannot be the file picker on Hyprland.

## Undo

- Repo versions from before the 2026-11-28 sync:
  `~/.local/state/impasto/backups/repo-before-local-sync-*`.
- Portal config before the picker change: `*.bak-kde` beside the files in
  `~/.config/xdg-desktop-portal/`.
- Any single change: revert its file, or `git checkout -- <file>` for the
  tracked ones (this also drops my edits to that file).

## Not mine, please confirm

(PhoneBox was removed 2026-11-28; backup in `~/.local/state/impasto/backups/phonebox-*`.)
Shelly, `btrfs-assistant`,
the `ufw` rules, `scx`, Flatpak apps and Brave: set up by someone other than
this setup. Listed here only so they are not mistaken for impasto.
