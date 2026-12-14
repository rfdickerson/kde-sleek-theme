#!/usr/bin/env bash
# Install the Takt packages. Do not modify desktop settings.
set -euo pipefail
cd -- "$(dirname -- "$0")"
destination="${XDG_DATA_HOME:-$HOME/.local/share}"
packages=(
    wallpapers/Takt
    wallpapers/TaktFolio
    wallpapers/TaktSlate
    plasma/desktoptheme/takt
    plasma/look-and-feel/org.takt.desktop
    plasma/plasmoids/org.takt.dashboard
    plasma/plasmoids/org.takt.folio.tray
    color-schemes/Takt.colors
    color-schemes/TaktPlum.colors
    color-schemes/TaktRose.colors
    color-schemes/TaktBlue.colors
    color-schemes/TaktGraphite.colors
    kwin/decorations/org.takt.kwin
    kwin/tabbox/org.takt.switcher
    icons/Takt
    konsole/TaktPlum.colorscheme
    konsole/TaktPlum.profile
    konsole/Takt.colorscheme
    konsole/Takt.profile
    konsole/TaktTabs.qss
    org.kde.syntax-highlighting/themes/Takt.theme
    org.kde.syntax-highlighting/themes/TaktPlum.theme
)
case "${1:-}" in
    ""|--remove) ;;
    *) echo "Usage: ./install.sh [--remove]" >&2; exit 2 ;;
esac
# Only upgrade exact copies of known Takt packages.
declare -A previous=(
    [wallpapers/TaktSlate]="7efc5afa53108c515e69c92655120cdf2ac68e33856dfd66faceafbc2167cf61"
    [plasma/plasmoids/org.takt.folio.tray]="6f94072fcc5706cfa310440db1e50dee9a9634787ad51c0e6447d3d598f4dfd8 69ab8079d3cd9337ad03285c941d687f49b9daee8dcd1b17b26df8eea9279d5b"
    [wallpapers/TaktFolio]="2183d348e9a65431cf17d9c0e840989f3e0d7d730e1a81859405e66704bfb924"
    [wallpapers/Takt]="cf63de998688cf7e90bd1a3fc0dd3a3c28ee57e70d2e48c23856b0045b8905fd"
    [kwin/tabbox/org.takt.switcher]="706fe2d7b28f09ee4d1a43a92f031e3fa01cbc6b6af1740e2a93defa90a0b76d 5852337deade50956d911887cdf46edb88c67c2e785c34c2d701764a660b7fc3"
    [icons/Takt]="77cd42e0c48d0bae99f87a6224aa1941b07d710d404776817e2507be151caea6 6e7eeebb8dc89cdf59bd7d1e602fe5aeb27c3be3657d92d2aa47a0d2a8349b46 cbc21339e8626ae98244dc269fba277ac428c491dac739f6ed1ec9975b024ebe b4533d7f77db833b03894d88c6cefb3c2914e25c39aedf8c4dc7b8e3873c1e08 2e648933d2560bbcd6452389a3aec5fb1c4d43745867e4ba19c552a31315cdda 949eb6614a771b9d4d6eeceeab728adfd3ebe9dbb8f05e0e6fa1ef501c7a2c57 75c382516da94cc7f4230452d17b669d183ce6fc07e7ba9e76a4d8d0afd27bb7 2fc8b6f5158777f01f2fc448ea35b1ae4c1c387fc15be2eac9f75a028f38f0ff"
    [plasma/desktoptheme/takt]="138faa41117e8f132588a3d7ef0e7a61de2f1695f390759653a3838263361925 198971b72661d892ee667175ec16db47315db3983ebde694dff8cf83d811efba 2653524f09c68bb75a2c53d0944747fb84727d71b3248fe5d7dbada382ca6128 2e36258521ecc2d0fdc8b97ce128392e1c8b11c480e8b8b7826e67cdaf2865d3 cb569f27249f73542e2b1c7cd16f543597de83aa94fed67c68f38897f4ea7cc8 37af0a01d57f51e7a07fe148db40817c6918e4c1cc7063e3f012af9995f02144 9326fa3aa09e3ff0d8ad059dbe4f215f8bc48d7d83b3a59561cd7a4a200822ad be043ffc558f1b480b8c69f4adcb2c05489756a7962cf9ca2d76c92fb6680638 cee1fb1b24d4138dcf94c7960ea48b3716c941d967feaa267c48bf6d69d7bffe 7a1e64f0a832634c0e34a136a59ea474dab39e595c3393b948a7355dd5159963 6a4189853a330ca2197e3e3d1079ebbf645151e0ac284da4c0c514bc0edcc2a6 340047e856ce50ff1a51addaaebbebd9e9b13991f3d804cf712d564807dce77b"
    [plasma/plasmoids/org.takt.dashboard]="92f52d4cb24b083207bb19cd0a4be6716905f8e038e938e212973194369dc8a6 96c205c72521ab8dbccddfabc72a167c8ed40caa85716ac2f64e5f47ca744a22 410778782a4b92b138abcb48ff1f3e86840e3810322a4e71594a33ad3a89205d df41badb01413065f3c4306e5aede9f19e7138c5b5d87786927c52e534c3bc80 d59de43b52d7491a8b54321a391018ec35a0fed334947dbc9c207d40e03edacd d6318295f72baf92a5ce72433c4e3b2ff73b5dd1c9f148658e34a88a40eb564b cf254b65348151a7560a21ca5a9c16b1f94f0f76448fd3d52f97f4fb0d1e3195 7067eade58b90545ee122d75f10c4382c7ad07e013c6e90d77aba310802adcf9 6070cd4f0b0a3ac22103d22cc40218faadf39e4a630455445ccd6c73b75ece84 582626f8246b8bc47367f82d43b846260f3c36a3978ebf7af5779add95201002 e79ef577c80546c03b688f94b34afc95dcb16732a2d8389dc94fe5dff3d7caab 81fe824e01abfc6127f297c5c2c37d647aaf2f4b6ddabf4497d4acc05fc95c2d e1a69021a51040b5e89cb8235461f9ababe03e12511c95e213ea971b766c9871 54e0e5cb1357b47a7e5004d6250db85b66e029ec9e906cc97bca2cc66b6234de 549ea9f754e675e4a4076ca988f1307ca742055afad000e374b7d79bd8832151 0106786381f4ba765266249e30e9e7234b9fccaa5e30f7770aa62d790af73858"
    [plasma/look-and-feel/org.takt.desktop]="15dfb33c56b2ab6c397e298f84507e76a2fe602c03c540572e27b2534805237e cc662507dae9241c04529636d0999caff30969542ea1a35eff292f8556235f2d 1a8422295bde999f978ba412e6f26b07b992680c4bf0bd41a273254c37f8df1d d393538547716446f137e797f66212b180e063e988caa67e3bd2a0c01b8ef5ed 746fd67c5f8a8645be865e786a67f0db79ec8c51fbb3044c0d1a54f9abfffff5 436be18c73045c6f5907630dae7b995e5dea9ae6096ebca689930c0c665ef10a ac75a2122af352326585fc913b8ccb27d0dcaf9abe8ffd7f782e0267c1834985"
    [color-schemes/Takt.colors]="f91f2daa4756169ec9accd410d5290f2466b1ccbb52ee32236da2f25d44cb9bc 5f7b4e11165442f51bfb88217e483a88b2c447098dad5b047326f8da288f650d"
    [kwin/decorations/org.takt.kwin]="be68ac0a020bbeae3936a63285bb78449fcb1eeaf0995ea34a14e3bbfbc1c838 4e4d168eeea73712f964da3c28f4c0791dabd5acb46d923130c7f7d8433f6cd6 281dc049c969f0680fef76a137ab0a0ce2ef1c37350f38c1ee12605610e04773 bf36718a66cbfe3dd77a747aa69a9c1ad4f84ddbe6f34d482eb2160bd23d9ebd 76dfd7b9cc090935de1873ea4c6391a2ac9ae07392b09638239e1f6588219f08 e7f00f4a2f4770487338609379491f36c7f76f9e5e052bafafb8338260382b8b a30af2cd244ccae1e808f901b5720e772f43877be3fb28de19500834b2c9ae22 c8c6c8a7d7b03db7ccdec4ad504a484fedca2b8b98562f7e34302c3c18b4c811 2fe1c05fc10854320482a9091741b03082852ee43d747e4c538b88c23efb9e2f 1b9d4592e8b89ea647b1a56ee75ae7056d5fd4af5b44c267a032060c7194bf38 0b05da1342557e60713e93298ec07900a1c4aa389e7054b8a879d2907135aa53 79f191b4339cca2eef731a8ab249504105f8f3d31ad5b43e0f130c142c162f0b e11db82ecf6ab9f4e23423b6a21aa86726be066f89436446ba2193101cbe8f4f eefa5bd2df21056b3a34260a58c8e20a9cd71fef25aaf344dcd61888083205cf 4d89fb6c01e0d3f7b6f7c2ed7b1e5de69954a6d54358cf909178677e7d4aa16b"
)
declare -A upgrade
matches_previous_takt() (
    cd -- "$destination" || exit 1
    [[ -n "${previous[$1]:-}" && -z "$(find "$1" ! -type d ! -type f -print -quit)" ]] || exit 1
    local hash
    hash=$(find "$1" -type f -print0 | LC_ALL=C sort -z | xargs -0 sha256sum | sha256sum) || exit 1
    [[ " ${previous[$1]} " == *" ${hash%% *} "* ]]
)
# Check every destination before making any changes. Preserve customized files.
for pkg in "${packages[@]}"; do
    target="$destination/$pkg"
    if [[ -L "$target" ]] || { [[ -e "$target" ]] && ! diff -qr --no-dereference "share/$pkg" "$target" >/dev/null; }; then
        if [[ -z "${1:-}" ]] && matches_previous_takt "$pkg"; then
            upgrade[$pkg]=yes
            continue
        fi
        echo "Different files already exist at $target. Back them up and move them aside first." >&2
        exit 1
    fi
done
for pkg in "${packages[@]}"; do
    target="$destination/$pkg"
    if [[ "${1:-}" == --remove ]]; then
        if [[ -e "$target" ]]; then
            # Delete only files also present in the matching source package.
            if [[ -d "$target" ]]; then
                while IFS= read -r -d '' path; do
                    rm -- "$target/${path#share/$pkg/}"
                done < <(find "share/$pkg" -type f -print0)
                find "$target" -depth -type d -empty -delete
            else
                rm -- "$target"
            fi
        fi
    elif [[ ! -e "$target" || -n "${upgrade[$pkg]:-}" ]]; then
        mkdir -p -- "$(dirname -- "$target")"
        cp -RT --remove-destination -- "share/$pkg" "$target"
        # Only retire the old button component after verifying the complete prior package.
        if [[ "$pkg" == kwin/decorations/org.takt.kwin && -n "${upgrade[$pkg]:-}" ]]; then
            rm -f -- "$target/contents/ui/Bevel.qml"
        fi
    fi
done
if [[ "${1:-}" == --remove ]]; then
    echo "Removed Takt from $destination."
else
    echo "Takt is available in Global Theme and Add Widgets. Desktop settings were left unchanged."
fi
