#!/bin/sh
# hearthglass-hermes installer (POSIX sh, no sudo, idempotent).
#
# Copies the 18 hearthglass skins and the desktop picker plugin into the
# Hermes home, resolving that home the way the desktop app does
# (electron/data-paths.mjs: normalizeHermesHomeRoot):
#   - $HERMES_HOME if set, with a trailing profiles/<name> stripped back
#     to the parent home (the app-level root, not the profile directory)
#   - otherwise ~/.hermes (plus $HERMES_DATA_DIR_SUFFIX when set)
# $HOME is honoured, so HOME=/scratch ./install.sh installs into the
# scratch tree only.
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

# normalize_hermes_home <path> — print the app-level Hermes home for a
# candidate path: expand a leading ~, make absolute, drop trailing
# slashes, and map .../profiles/<name> back to its parent home.
normalize_hermes_home() {
    _p=$1
    case $_p in
        '~') _p=$HOME ;;
        '~/'*) _p=$HOME/${_p#~/} ;;
    esac
    case $_p in
        /*) ;;
        *) _p=$(pwd)/$_p ;;
    esac
    while [ "$_p" != "/" ]; do
        case $_p in
            */) _p=${_p%/} ;;
            *) break ;;
        esac
    done
    _parent=$(dirname -- "$_p")
    _base=$(basename -- "$_parent")
    _lower=$(printf '%s' "$_base" | tr '[:upper:]' '[:lower:]')
    if [ "$_lower" = "profiles" ]; then
        dirname -- "$_parent"
    else
        printf '%s\n' "$_p"
    fi
}

if [ -n "${HERMES_HOME:-}" ]; then
    HERMES_ROOT=$(normalize_hermes_home "$HERMES_HOME")
else
    if [ -z "${HOME:-}" ]; then
        printf '%s\n' "install.sh: HOME is not set and HERMES_HOME is not set; cannot resolve the Hermes home." >&2
        exit 1
    fi
    HERMES_ROOT="$HOME/.hermes${HERMES_DATA_DIR_SUFFIX:-}"
fi

PLUGIN_SRC="$SCRIPT_DIR/desktop-plugin/hearthglass-themes/plugin.js"
SKINS_SRC="$SCRIPT_DIR/skins"
if [ ! -f "$PLUGIN_SRC" ]; then
    printf '%s\n' "install.sh: missing $PLUGIN_SRC (run this from a full clone of hearthglass-hermes)." >&2
    exit 1
fi
if ! ls "$SKINS_SRC"/*.yaml >/dev/null 2>&1; then
    printf '%s\n' "install.sh: no skins found in $SKINS_SRC (run this from a full clone of hearthglass-hermes)." >&2
    exit 1
fi

# Count the skins so the summary can say exactly what landed.
set -- "$SKINS_SRC"/*.yaml
SKIN_COUNT=$#

PLUGIN_DEST_DIR="$HERMES_ROOT/desktop-plugins/hearthglass-themes"
mkdir -p "$PLUGIN_DEST_DIR"
cp "$PLUGIN_SRC" "$PLUGIN_DEST_DIR/plugin.js"
printf 'plugin: %s\n' "$PLUGIN_DEST_DIR/plugin.js"

ROOT_SKINS="$HERMES_ROOT/skins"
mkdir -p "$ROOT_SKINS"
cp "$SKINS_SRC"/*.yaml "$ROOT_SKINS/"
printf 'skins:  %s (%s files)\n' "$ROOT_SKINS" "$SKIN_COUNT"

# Every existing profile gets the same skin files. Files are only added:
# a differently-named active skin in a profile is never touched or removed.
PROFILE_COUNT=0
for profile_dir in "$HERMES_ROOT/profiles"/*; do
    [ -d "$profile_dir" ] || continue
    mkdir -p "$profile_dir/skins"
    cp "$SKINS_SRC"/*.yaml "$profile_dir/skins/"
    PROFILE_COUNT=$((PROFILE_COUNT + 1))
    printf 'skins:  %s/skins (%s files)\n' "$profile_dir" "$SKIN_COUNT"
done

cat <<EOF

Installed into $HERMES_ROOT
  skins: $SKIN_COUNT files (root + $PROFILE_COUNT existing profile(s))
  plugin: desktop-plugins/hearthglass-themes/plugin.js

Next step: open Hermes Desktop and pick a hearthglass family in
Settings -> Appearance, or with Cmd-K. If a family does not appear,
run Cmd-K -> "Reload desktop plugins" (the app also hot-reloads
plugins within seconds).

For the CLI/TUI instead:

  hermes config set display.skin hearthglass

(other families: replace the last word, e.g. seaglass-light;
back to stock with: hermes config set display.skin default)
EOF
