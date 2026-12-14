#!/usr/bin/env bash
# Exercise the shipping files without modifying the desktop session.
set -euo pipefail
cd "$(dirname "$0")/.."
root=$PWD
out="$root/dist/${1:-1.7.0-beta.2}/initial"
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
export HOME="$work/home" XDG_CONFIG_HOME="$work/config" XDG_DATA_HOME="$work/data"
export XDG_CACHE_HOME="$work/cache" XDG_STATE_HOME="$work/state" XDG_RUNTIME_DIR="$work/runtime"
export QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software QT_QPA_PLATFORMTHEME=kde
export DBUS_SESSION_BUS_ADDRESS="unix:path=$work/no-session"
mkdir -p -m700 "$HOME" "$XDG_CONFIG_HOME" "$XDG_RUNTIME_DIR"
for dir in github store; do (cd "$out/$dir" && sha256sum -c SHA256SUMS); done
cmp Takt-Plasma6.zip "$out"/github/*.zip
unzip -q "$out"/github/*.zip -d "$work"
cd "$work/Takt"
bash install.sh
bash install.sh
for dir in plasma kwin konsole icons color-schemes wallpapers org.kde.syntax-highlighting; do
    diff -qr "share/$dir" "$XDG_DATA_HOME/$dir"
done
printf '[Theme]\nname=takt\n' > "$XDG_CONFIG_HOME/plasmarc"
cp share/color-schemes/Takt.colors "$XDG_CONFIG_HOME/kdeglobals"
if [[ -n "${QMLTESTRUNNER:-}" ]]; then
    "$QMLTESTRUNNER" -input tools
    cp /usr/share/color-schemes/BreezeDark.colors "$XDG_CONFIG_HOME/kdeglobals"
    "$QMLTESTRUNNER" -input tools
    cp share/color-schemes/Takt.colors "$XDG_CONFIG_HOME/kdeglobals"
else
    echo 'QML tests skipped. Set QMLTESTRUNNER to the Qt 6 qmltestrunner path.' >&2
fi
bash style/build.sh "$work/plugin"
"$(qtpaths6 --query QT_INSTALL_LIBEXECS)/moc" $(pkg-config --cflags Qt6Widgets) tools/tst_style.cpp -o "$work/tst_style.moc"
c++ -std=c++17 -I"$work" tools/tst_style.cpp $(pkg-config --cflags --libs Qt6Widgets) -o "$work/teststyle"
QT_PLUGIN_PATH="$work/plugin" "$work/teststyle"
echo 'local override' >> "$XDG_DATA_HOME/konsole/Takt.profile"
if bash install.sh 2>/dev/null; then echo 'Modified files were not protected' >&2; exit 1; fi
cp share/konsole/Takt.profile "$XDG_DATA_HOME/konsole/"
bash install.sh --remove
test ! -e "$XDG_DATA_HOME/plasma/plasmoids/org.takt.dashboard"
export XDG_DATA_HOME="$work/store"
for spec in PlasmaStyle:Plasma/Theme Dashboard:Plasma/Applet Panel:Plasma/Applet Switcher:KWin/WindowSwitcher Global:Plasma/LookAndFeel; do
    kpackagetool6 -t "${spec#*:}" -i "$out"/*/Takt-"${spec%:*}".zip
done
kpackagetool6 -t KWin/Decoration -i "$PWD/share/kwin/decorations/org.takt.kwin"
unzip -q "$out/store/Takt-Icons.zip" -d "$XDG_DATA_HOME/icons"
test -f "$XDG_DATA_HOME/icons/Takt/index.theme"
mkdir -p "$XDG_DATA_HOME/color-schemes"
cp "$out"/store/*.colors "$XDG_DATA_HOME/color-schemes/"
for file in "$out"/store/*.colors; do cmp "$file" "share/color-schemes/$(basename "$file")"; done
node tools/check-layout.cjs "$XDG_DATA_HOME"
echo 'Release package checks passed'
