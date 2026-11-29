# Read this before changing anything on this machine's desktop config

You are working on a personal setup: **CachyOS + Hyprland + the impasto
Quickshell shell**, heavily customised. Changes here are easy to lose or break
without noticing. This folder (`~/impasto/local/`) is its own small git repo and
the safety net. Follow the rules below on every change, however small.

`README.md` is the human map of what was changed and why. `CHANGELOG.md` is the
running log. This file is the rules. The user rarely edits config by hand: **you
make the changes, so keeping this repo current is your job, not theirs.**

## The workflow (every change, in this order)

1. `local/sync.sh status`: anything not `ok` means live differs from the saved
   copy. Find out why before editing on top of it.
2. Decide where the change goes (table below). Back up what you overwrite.
3. Make the change, then test it the real way (screenshot with `grim`).
4. A file I have not edited before: `local/sync.sh track <path>`.
5. Finish with **`local/sync.sh done "what changed and why"`**. It saves every
   tracked file, logs a line in `CHANGELOG.md` and commits in this repo (not in
   `~/impasto`, nothing is pushed). Do this without being asked.
6. Tell the user what you changed, what you did not verify, and anything that
   needs their sudo.

## Where a change goes

| The user asks for | Put it in | Notes |
|---|---|---|
| A keybind | `~/.config/hypr/custom/keybinds.lua` | Never `hypr/modules/`. `hyprctl reload`, then test the key. |
| A window rule (float, opacity, blur, size) | `~/.config/hypr/custom/windowrules.lua` | Find the class with `hyprctl clients`; it is often not the app's name. |
| An env var, cursor, monitor | `~/.config/hypr/custom/env.lua` / `monitors.lua` | |
| Colours or theming of an app | the generator in `~/.config/quickshell/scripts/theme_manager.py` | Not the generated output (rule 5). Track the script. |
| A new shell setting or toggle | `~/.config/quickshell/` (`settings/*.qml`, `services/*.qml`) | Track each file. Quickshell hot-reloads. |
| A GTK/Qt/KDE setting | the tool's own file, then track it | GTK also reads gsettings first. |
| A portal, terminal or default-app change | `~/.config/xdg-desktop-portal/`, `mimeapps.list`, `xdg-terminals.list` | |
| Something that needs root (`/etc`, `/usr`, packages) | give the user the command | Document it in `README.md`. |
| A new package | tell the user the `paru -S` line | Add it to `README.md` > Packages. |

If it is not in the table, prefer a place `./setup` never writes, and say so.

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
3. **After every change, run `local/sync.sh done "..."`** (see the workflow).
   Committing in `~/impasto/local` is expected. **Pushing is not**: this repo's
   remote is the user's **PUBLIC** `adtytiw/dotfiles`, branch `impasto` (never
   `main`, which holds their other dotfiles). Push only when the user asks
   (`git -C ~/impasto/local push`, which targets that branch). Everything
   committed here becomes public, so never add credentials or personal data. Commits
   must stay authored as `85674450+adtytiw@users.noreply.github.com`, never a
   real email address. Committing or pushing in `~/impasto`
   is never allowed (rule 6).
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
   `git checkout`, `git reset`, `git stash`, `git commit` or `git push` in
   `~/impasto`, `rm -r` of a config folder. The user has uncommitted edits in
   `~/impasto` too.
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

## Following upstream impasto (decided 2026-11-29)

This setup is **pinned** to impasto commit `311b808` (2026-11-15) and is kept
as its own source of truth. Do not run `./setup update`, `git pull` or fetch
in `~/impasto` to "catch up", and do not suggest it unprompted. The drift is
small and known: 27 impasto-owned files edited (about 875 changed lines, 520 of
them the app writers in `theme_manager.py`), plus 16 files that are wholly
the user's and sit outside impasto's tree.

**When the user says they want to update from upstream, fork first.** Do not
merge by hand through `.new` files. Then:

1. Ask before creating anything on GitHub; a fork and anything pushed to it is
   public (same rule as rule 3).
2. Fork `andreumassanet/impasto` and put the edits on a branch of the fork, one
   commit per feature, so upstream can be rebased under them. `tracked.txt`
   lists the files; `files/` holds the edited copies; `CHANGELOG.md` and
   `README.md` say what each change is and why.
3. Rebase onto upstream's new head and resolve conflicts there. The likely
   ones are `theme_manager.py` and `Bar.qml`. Consider moving the app writers
   out of `theme_manager.py` into their own module first, to cut future
   conflicts.
4. Never touch the user's uncommitted edits in `~/impasto` (25 files at the
   time of writing) without asking; work in a separate clone or worktree.
5. Re-verify the real things afterwards (the bar, the themed apps, the portals)
   with screenshots, and update this section's pin and numbers.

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
local/sync.sh done "…"          # save + note + commit (use this to finish)
# gsettings / KDE keys are not files: they are written in README.md >
# "Rebuilding the non-file settings". If you change one, update that block.
cd ~/impasto && ./setup files list      # read-only: what setup would keep
```

## Where to look

- `README.md`: what each customisation is, where it lives, update checklist.
- `CHANGELOG.md`: newest at the bottom.
- `history/LOCAL-CHANGES.md`: the older ledger (items 1-23 + the inventory).
- `~/.local/state/impasto/backups/`: everything `setup` or `sync.sh` replaced.
