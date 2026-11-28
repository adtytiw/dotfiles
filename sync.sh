#!/usr/bin/env bash
# Keeps a copy of every file I changed by hand, so it survives `./setup update`,
# `git pull`, a reinstall, or a mistake. The copies live in files/, laid out
# exactly like $HOME. tracked.txt lists which files are covered.
#
#   local/sync.sh status             what differs between live and the copies
#   local/sync.sh save [path...]     live -> copies (all tracked, or just those)
#   local/sync.sh track <path>...    start tracking a file, and copy it now
#   local/sync.sh untrack <path>...  stop tracking (the copy is kept)
#   local/sync.sh diff [path...]     show what changed since the last save
#   local/sync.sh restore [--dry-run] [path...]
#                                    copies -> live; a differing live file is
#                                    backed up first
#   local/sync.sh note "text"        add a dated line to CHANGELOG.md
#   local/sync.sh done "text"        save + note + commit, in this repo only
#   local/sync.sh list               the tracked paths
#
# Paths are $HOME-relative (.config/hypr/custom/env.lua), ~/..., or absolute
# under $HOME. Only user files: root-owned files (/etc, /usr) are documented in
# README.md, never copied. Anything that looks like a secret is refused.
set -uo pipefail

here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
list=$here/tracked.txt
mirror=$here/files
changelog=$here/CHANGELOG.md
backups=${XDG_STATE_HOME:-$HOME/.local/state}/impasto/backups/local-restore-$(date +%Y%m%d-%H%M%S)
MAX_BYTES=1048576

die() { printf 'error: %s\n' "$*" >&2; exit 2; }

# Turns what the user typed into a $HOME-relative path, or dies.
rel_of() {
    local p=$1
    case $p in
        "~/"*) p=$HOME/${p#"~/"} ;;
        /*) ;;
        *) p=$HOME/$p ;;
    esac
    [[ $p == "$HOME"/* ]] || die "$1 is not under \$HOME"
    p=${p#"$HOME"/}
    [[ $p != *..* ]] || die "$1 has '..' in it"
    printf '%s' "$p"
}

# Refuses anything that could hold a credential. Cheap and blunt on purpose.
check_safe() {
    local rel=$1 lower
    lower=$(printf '%s' "$rel" | tr 'A-Z' 'a-z')
    case $lower in
        .ssh/*|.gnupg/*|.config/gh/*|.config/bravesoftware/*|.config/mozilla/*|.config/zen/*|\
        .config/discord/*|.config/vesktop/*|.local/share/keyrings/*|.local/share/kwalletd/*|\
        *accounts.json|*hosts.yml|*.env|*.env.*|*.key|*.pem|*.gpg|*id_rsa*|*id_ed25519*|\
        *token*|*secret*|*credential*|*password*|*passwd*|*cookie*|*wallet*|*.sqlite|*.db)
            die "$rel looks like it could hold a secret, so it is not tracked" ;;
    esac
}

check_trackable() {
    local rel=$1
    check_safe "$rel"
    [[ -e $HOME/$rel ]] || die "$rel does not exist"
    [[ -f $HOME/$rel && ! -L $HOME/$rel ]] || die "$rel is not a regular file (directories and links are not tracked)"
    local size
    size=$(stat -c %s "$HOME/$rel")
    (( size <= MAX_BYTES )) || die "$rel is $size bytes, over the $MAX_BYTES limit"
}

tracked() { grep -v -E '^[[:space:]]*(#|$)' "$list" 2>/dev/null | sed 's/[[:space:]]*#.*$//; s/[[:space:]]*$//' | sort -u; }

is_tracked() { tracked | grep -qxF -- "$1"; }

# The paths a command acts on: those given, else every tracked file.
targets() {
    if (( $# )); then
        local a r
        for a in "$@"; do r=$(rel_of "$a") || exit 2; is_tracked "$r" || die "$r is not tracked (use: track)"; printf '%s\n' "$r"; done
    else
        tracked
    fi
}

copy_in() {   # live -> mirror
    local rel=$1
    check_trackable "$rel"
    mkdir -p "$mirror/$(dirname "$rel")"
    cp -p "$HOME/$rel" "$mirror/$rel"
}

cmd_status() {
    local bad=0 total=0 rel
    while IFS= read -r rel; do
        [[ -n $rel ]] || continue
        total=$((total + 1))
        if [[ ! -e $HOME/$rel ]]; then
            printf 'GONE      %s  (live file is missing; restore it, or untrack)\n' "$rel"; bad=$((bad + 1))
        elif [[ ! -e $mirror/$rel ]]; then
            printf 'UNSAVED   %s  (no copy yet; run save)\n' "$rel"; bad=$((bad + 1))
        elif ! cmp -s "$HOME/$rel" "$mirror/$rel"; then
            printf 'CHANGED   %s  (live differs from the copy; run save)\n' "$rel"; bad=$((bad + 1))
        else
            printf 'ok        %s\n' "$rel"
        fi
        # Files `./setup` manages: say so when its copy in the repo differs.
        if [[ -e $HOME/impasto/home/$rel && -e $HOME/$rel ]] && ! cmp -s "$HOME/impasto/home/$rel" "$HOME/$rel"; then
            printf '          note: ~/impasto/home/%s differs from live, so ./setup would keep live and write a .new\n' "$rel"
        fi
    done < <(tracked)
    printf '\n%d tracked, %d need attention\n' "$total" "$bad"
    (( bad == 0 ))
}

cmd_save() {
    local rel n=0
    while IFS= read -r rel; do
        [[ -n $rel ]] || continue
        if [[ ! -e $HOME/$rel ]]; then printf 'skipped   %s (live file is missing)\n' "$rel"; continue; fi
        if [[ -e $mirror/$rel ]] && cmp -s "$HOME/$rel" "$mirror/$rel"; then continue; fi
        copy_in "$rel" && printf 'saved     %s\n' "$rel" && n=$((n + 1))
    done < <(targets "$@")
    printf '%d file(s) saved\n' "$n"
}

cmd_track() {
    (( $# )) || die "track what? give a path"
    local a rel
    for a in "$@"; do
        rel=$(rel_of "$a") || exit 2
        check_trackable "$rel"
        if is_tracked "$rel"; then printf 'already   %s\n' "$rel"
        else printf '%s\n' "$rel" >> "$list"; printf 'tracking  %s\n' "$rel"; fi
        copy_in "$rel"
    done
    sort -u -o "$list" "$list"
}

cmd_untrack() {
    (( $# )) || die "untrack what? give a path"
    local a rel
    for a in "$@"; do
        rel=$(rel_of "$a") || exit 2
        grep -vxF -- "$rel" "$list" > "$list.tmp" || true
        mv "$list.tmp" "$list"
        printf 'untracked %s (the copy in files/ is kept)\n' "$rel"
    done
}

cmd_diff() {
    local rel
    while IFS= read -r rel; do
        [[ -n $rel && -e $HOME/$rel && -e $mirror/$rel ]] || continue
        cmp -s "$mirror/$rel" "$HOME/$rel" || diff -u --label "saved/$rel" --label "live/$rel" "$mirror/$rel" "$HOME/$rel"
    done < <(targets "$@")
    return 0
}

cmd_restore() {
    local dry=0
    if [[ ${1:-} == --dry-run ]]; then dry=1; shift; fi
    local rel n=0
    while IFS= read -r rel; do
        [[ -n $rel ]] || continue
        [[ -e $mirror/$rel ]] || { printf 'skipped   %s (no saved copy)\n' "$rel"; continue; }
        check_safe "$rel"
        if [[ -e $HOME/$rel ]] && cmp -s "$mirror/$rel" "$HOME/$rel"; then continue; fi
        if (( dry )); then printf 'would     restore %s\n' "$rel"; n=$((n + 1)); continue; fi
        if [[ -e $HOME/$rel ]]; then
            mkdir -p "$backups/$(dirname "$rel")"
            cp -p "$HOME/$rel" "$backups/$rel"
        fi
        mkdir -p "$(dirname "$HOME/$rel")"
        cp -p "$mirror/$rel" "$HOME/$rel"
        printf 'restored  %s\n' "$rel"; n=$((n + 1))
    done < <(targets "$@")
    (( dry )) && printf '%d file(s) would be restored (dry run)\n' "$n" || printf '%d file(s) restored%s\n' "$n" "$([[ -d $backups ]] && printf '; replaced files are in %s' "$backups")"
}

cmd_note() {
    (( $# )) || die 'note what? sync.sh note "what you changed and why"'
    [[ -e $changelog ]] || printf '# Change log\n\nNewest at the bottom. Add a line with: local/sync.sh note "..."\n\n' > "$changelog"
    printf -- '- %s  %s\n' "$(date '+%Y-%m-%d %H:%M')" "$*" >> "$changelog"
    printf 'noted in CHANGELOG.md\n'
}

# The one call that finishes a change: copies every tracked file, logs the
# change, and commits in THIS repo (never in ~/impasto, and nothing is pushed).
cmd_done() {
    (( $# )) || die 'done what? local/sync.sh done "what changed and why"'
    cmd_save
    cmd_note "$@"
    git -C "$here" add -A
    if git -C "$here" diff --cached --quiet; then
        printf 'nothing new to commit\n'
    else
        git -C "$here" commit -q -m "$*" && printf 'committed %s\n' "$(git -C "$here" log -1 --format='%h %s')"
    fi
    cmd_status | tail -1
}

case ${1:-help} in
    status)  shift; cmd_status "$@" ;;
    save)    shift; cmd_save "$@" ;;
    track)   shift; cmd_track "$@" ;;
    untrack) shift; cmd_untrack "$@" ;;
    diff)    shift; cmd_diff "$@" ;;
    restore) shift; cmd_restore "$@" ;;
    note)    shift; cmd_note "$@" ;;
    done)    shift; cmd_done "$@" ;;
    list)    tracked ;;
    *)       sed -n '2,24p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//' ;;
esac
