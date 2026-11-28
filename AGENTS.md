# Read this before changing anything on this machine's desktop config

You are working on a personal setup: **CachyOS + Hyprland + the impasto
Quickshell shell**, heavily customised. Changes here are easy to lose or break
without noticing. This folder (`~/impasto/local/`) is its own small git repo and
the safety net. Follow the rules below on every change, however small.

`README.md` is the human map of what was changed and why. `CHANGELOG.md` is the
running log. This file is the rules.

## The three layers (know which one you are touching)

1. **Live files**: what actually runs, under `~/.config`, `~/.local`.
2. **The impasto repo**: `~/impasto/` (upstream git clone). `./setup update`
   copies its `home/` tree over the live files. Rules `setup` follows: a file I
   edited is **kept** and upstream's new version is written beside it as `.new`;
   a deleted file **stays deleted**; extras (like the boot splash) run **once**;
   `~/.config/hypr/custom/` and anything it never installed are **never
   touched**.
3. **Outside impasto**: portal config, gsettings, icon themes, packages,
   `/etc`. `./setup` does not know these exist.

`~/impasto/local/files/` holds a copy of every file I edited, laid out like
`$HOME`, and `tracked.txt` lists them. Use `local/sync.sh`, do not hand-copy.

## Rules

1. **Start with `local/sync.sh status`.** Anything not `ok` means live differs
   from the saved copy: find out why before you edit on top of it. Never assume
   upstream's version of a file is the one running.
2. **Back up before overwriting.** Copy the original to
   `~/.local/state/impasto/backups/` (or use `sync.sh restore`, which does it).
   Look at a target before you delete or overwrite it.
3. **After every change:**
   - `local/sync.sh track <path>` for a new file I edited (it refuses secrets),
     or `local/sync.sh save` for existing ones;
   - `local/sync.sh note "what changed and why"`;
   - commit in this repo: `git -C ~/impasto/local add -A && git -C
     ~/impasto/local commit -m "..."`. Commit only when asked, but always leave
     the tree saved and noted.
4. **Prefer update-safe places.** New Hyprland binds, rules and env go in
   `~/.config/hypr/custom/<module>.lua` (loaded after `modules/<module>.lua`),
   not in `hypr/modules/`. Editing an impasto file is allowed, but then it must
   be tracked (rule 3) and it can produce a `.new` on update.
5. **Do not edit generated files and expect them to stay.** `theme_manager.py`
   rewrites, on every palette change: `~/.config/gtk-3.0/gtk.css`,
   `gtk-4.0/gtk.css`, `~/.config/zapfast/themes/Impasto.json`,
   `hypr/accent.lua`, `hypr/layout.lua`, kitty/btop/cava/yazi themes, the KDE
   scheme. Change the **generator** (`quickshell/scripts/theme_manager.py`).
6. **Never run these without the user asking, in so many words:**
   `./setup update|install|sync|uninstall|files reset|--restore`, `git pull`,
   `git checkout`, `git reset` or `git stash` in `~/impasto`, `rm -r` of a
   config folder. The user has uncommitted edits in `~/impasto` too.
7. **Never read, print, copy or commit credentials**: `~/.config/gh`, browser
   profiles, `~/.ssh`, `~/.gnupg`, wallets, `accounts.json`, tokens, `.env`.
   `sync.sh` refuses them; keep to the same rule everywhere else.
8. **sudo is the user's.** Do not run it. Give the exact command for the user to
   run with `! sudo ...`. Root files (`/etc`, `/usr`) are documented in
   `README.md`, not mirrored.
9. **Check the real thing, then say what you did not check.** For UI changes
   take a screenshot (`grim`) of the real path (for the file picker, trigger the
   real portal, not a test window). Report failures and unverified parts plainly.
10. **Ask before widening scope.** Do what was asked; list follow-ups.

## Traps already hit (do not repeat)

- **`xdg-desktop-portal-gnome` cannot be the file picker on Hyprland**: it
  exposes Settings only and no dialog opens at all. The picker is the GTK3 one
  (`FileChooser = gtk`), restyled in `build_gtk3_css`.
- **Terminal apps from Nautilus** opened in Konsole until `xdg-terminal-exec`
  was installed and `~/.config/xdg-terminals.list` said `kitty.desktop`. The
  gsettings default-terminal key is ignored by GLib.
- **GTK reads the icon theme from gsettings before `settings.ini`.** Changing
  only the ini does nothing on Wayland.
- **Window classes differ from app names.** VS Code is `com.microsoft.VSCode`,
  not `code`. Check with `hyprctl clients` before writing a rule.
- **Blur on Electron/egui apps** needs a Hyprland opacity rule (0.90 like
  kitty); the app draws opaque.
- **Apps that rewrite their settings on exit** (ZapFast): `zapfast quit`, edit,
  relaunch.
- **A newly installed app has a blank icon in the bar** until `qs kill && qs -d`.
- **`pkill -f <name>` inside a script that contains `<name>` kills the script.**
  Use `systemctl --user restart` or `pkill -x`.
- **zsh does not split an unquoted `$var` on newlines.** Use `bash -c` and
  `while read`.
- **ZapFast's palette must come from the active theme**, not
  `~/.local/state/quickshell/dynamic-colors.json` (stale). Select "Impasto" once
  in ZapFast.
- **No boot splash on purpose**: `/etc/default/grub` has no `splash` and
  `mkinitcpio.conf` has no `plymouth` hook. Do not re-add them.
- **`~/.config/hypr/modules/` edits are update-exposed.** Move to `custom/`.

## Commands

```
local/sync.sh status            # is everything saved?
local/sync.sh save              # live -> copies
local/sync.sh track <path>      # start tracking a file (refuses secrets)
local/sync.sh diff              # what changed since the last save
local/sync.sh restore --dry-run # copies -> live, preview
local/sync.sh note "…"          # dated line in CHANGELOG.md
bash local/apply-outside.sh --dry-run   # the non-file settings (gsettings, icons)
cd ~/impasto && ./setup files list      # read-only: what setup would keep
```

## Where to look

- `README.md`: what each customisation is, where it lives, update checklist.
- `CHANGELOG.md`: newest at the bottom.
- `history/LOCAL-CHANGES.md`: the older ledger (items 1-23 + the inventory).
- `~/.local/state/impasto/backups/`: everything `setup` or `sync.sh` replaced.
