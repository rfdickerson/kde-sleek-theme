#!/usr/bin/env bash
# Build in a private directory so no binaries are shipped with the theme.
set -euo pipefail
cd "$(dirname "$0")"
dest=${1:?Pass an absolute plugin directory}
[[ "$dest" = /* ]] || exit 2
mkdir -p "$dest/styles"
work=$(mktemp -d)
trap 'rm -f "$work/takt.moc" "$work/takt.so"; rmdir "$work"' EXIT
read -ra flags <<< "$(pkg-config --cflags Qt6Widgets)"
read -ra libs <<< "$(pkg-config --libs Qt6Widgets)"
"$(qtpaths6 --query QT_INSTALL_LIBEXECS)/moc" "${flags[@]}" takt.cpp -o "$work/takt.moc"
"${CXX:-c++}" -O2 -std=c++17 -fPIC -shared -Wall -Wextra -I"$work" "${flags[@]}" takt.cpp "${libs[@]}" -o "$work/takt.so"
install -m 755 "$work/takt.so" "$dest/styles/takt.so"
