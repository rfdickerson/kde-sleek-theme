#!/usr/bin/env bash
# Launch one application with Takt using an isolated plugin build.
set -euo pipefail
app=${1:-}
case "$app" in
    kate|konsole) shift ;;
    *) printf 'Usage: %s {kate|konsole} [arguments...]\n' "$0" >&2; exit 2 ;;
esac
command -v "$app" >/dev/null || { printf '%s is not installed.\n' "$app" >&2; exit 127; }
style_dir=$(mktemp -d)
trap 'rm -f -- "$style_dir/styles/takt.so"; rmdir -- "$style_dir/styles" "$style_dir" 2>/dev/null || true' EXIT
bash "$(dirname -- "$0")/build.sh" "$style_dir"
export QT_PLUGIN_PATH="$style_dir${QT_PLUGIN_PATH:+:$QT_PLUGIN_PATH}"
if [[ "$app" == konsole ]]; then
    konsole --separate -style Takt "$@"
else
    kate --new -style Takt "$@"
fi
