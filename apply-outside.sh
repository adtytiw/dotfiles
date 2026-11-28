#!/usr/bin/env bash
# The settings outside impasto that are NOT plain files: gsettings, the KDE
# terminal key, the colour icon theme's symlinks, and the portal restart. User
# level only, no sudo. Files themselves (portal config, hypr/custom, ...) come
# back with `local/sync.sh restore`.
#
#   bash local/apply-outside.sh --dry-run   say what it would do
#   bash local/apply-outside.sh             apply
set -euo pipefail

DRY=0
[[ ${1:-} == --dry-run ]] && DRY=1
data=${XDG_DATA_HOME:-$HOME/.local/share}

say() { printf '  %s\n' "$*"; }
act() { if (( DRY )); then say "would: $*"; else "$@"; fi; }

echo "Colour icon theme (Fluent's coloured scalable icons at every size)"
base="$data/icons/Fluent-green-dark"
theme="$data/icons/Fluent-green-dark-colour"
if [[ -d $base/scalable ]]; then
    act mkdir -p "$theme/scalable"
    for kind in places mimetypes devices; do
        [[ -e $theme/scalable/$kind ]] || act ln -s "$base/scalable/$kind" "$theme/scalable/$kind"
    done
    # index.theme comes from: local/sync.sh restore .local/share/icons/Fluent-green-dark-colour/index.theme
    [[ -e $theme/index.theme ]] || say "missing  $theme/index.theme (run: local/sync.sh restore)"
    command -v gtk-update-icon-cache >/dev/null && act gtk-update-icon-cache -f -t "$theme" >/dev/null 2>&1 || true
else
    say "skipped  $base is not installed (the Fluent icon themes are yours, not impasto's)"
fi

echo "Desktop settings"
if command -v gsettings >/dev/null; then
    act gsettings set org.gnome.desktop.interface icon-theme 'Fluent-green-dark-colour'
    act gsettings set org.gnome.desktop.default-applications.terminal exec 'kitty'
    act gsettings set org.gnome.desktop.default-applications.terminal exec-arg '-e'
fi
if command -v kwriteconfig6 >/dev/null; then
    act kwriteconfig6 --file kdeglobals --group General --key TerminalApplication kitty
    act kwriteconfig6 --file kdeglobals --group General --key TerminalService kitty.desktop
fi

echo "Restarting the file-picker portal so it reads the config"
act systemctl --user restart xdg-desktop-portal xdg-desktop-portal-gtk || true
echo "Done. Still manual: packages (local/README.md) and picking Impasto once in ZapFast."
