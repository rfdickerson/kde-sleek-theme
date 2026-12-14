"""Build reproducible release archives from the reviewed project files."""
import argparse
import hashlib
import json
from pathlib import Path
from tempfile import TemporaryDirectory
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED
import shutil

ROOT = Path(__file__).resolve().parents[1]
VERSION = "1.7.0-beta.2"
KDE_VERSION = "1.6.91"
PACKAGES = {
    "PlasmaStyle": "plasma/desktoptheme/takt",
    "Panel": "plasma/plasmoids/org.takt.folio.tray",
    "Dashboard": "plasma/plasmoids/org.takt.dashboard",
    "Switcher": "kwin/tabbox/org.takt.switcher",
    "Global": "plasma/look-and-feel/org.takt.desktop",
}
PROVIDERS = ("colorschemes", "icons", "plasma-themes", "plasmoids", "kwinswitcher")


def tree(path):
    return {p.relative_to(path).as_posix(): p.read_bytes()
            for p in sorted(path.rglob("*")) if p.is_file() and not p.is_symlink()
            and not any(part.startswith(".") or part == "__pycache__" for part in p.parts)
            and p.suffix not in (".pyc", ".so", ".o", ".bak", ".qmlc")}


def archive(path, files):
    path.parent.mkdir(parents=True, exist_ok=True)
    with ZipFile(path, "w") as z:
        for name, content in sorted(files.items()):
            info = ZipInfo(name)
            info.create_system = 3
            info.external_attr = (0o100755 if name.endswith(("/install.sh", "/takt-dolphin")) else 0o100644) << 16
            z.writestr(info, content, compress_type=ZIP_DEFLATED, compresslevel=9)
    with ZipFile(path) as z:
        if z.testzip():
            raise ValueError(f"Invalid archive: {path}")


def checksums(path):
    entries = [f"{hashlib.sha256(f.read_bytes()).hexdigest()}  {f.relative_to(path)}\n"
               for f in sorted(path.rglob("*")) if f.is_file() and f.name != "SHA256SUMS"]
    (path / "SHA256SUMS").write_text("".join(entries))


def build(out, ids):
    share = ROOT / "share"
    store = out / "store"
    github = out / "github"
    files = {name: (ROOT / name).read_bytes() for name in
             ["LICENSE", "NOTICE.md", "README.md", "install.sh", "preview.png", "controls.png",
              "windows.png", "release/NOTES.md", "release/STORE.md", "release/PUBLISH.md"]}
    for folder in ("share", "style", "dolphin", "tools", "specimens"):
        for name, content in tree(ROOT / folder).items():
            if folder == "specimens" and (name.startswith("dolphin-concept") or
                                          Path(name).suffix not in (".png", ".mp4", ".md")):
                continue
            files[folder + "/" + name] = content
    for meta in share.rglob("metadata.json"):
        updated = {PACKAGES[k] for k in ("PlasmaStyle", "Panel", "Global")} | {"wallpapers/TaktSlate"}
        expected = KDE_VERSION if meta.parent.relative_to(share).as_posix() in updated else "1.6.90"
        if json.loads(meta.read_text())["KPlugin"]["Version"] != expected:
            raise ValueError(f"Unexpected version: {meta}")
    archive(github / f"Takt-Plasma6-{VERSION}.zip", {"Takt/" + n: b for n, b in files.items()})
    for kind, folder in PACKAGES.items():
        package = tree(share / folder)
        package["LICENSE"] = files["LICENSE"]
        destination = store
        if kind == "Global":
            # The Store extracts Aurorae decorations into a different directory
            # from KWin/Decoration. Leave the user's current border in place.
            # The layout script sets native solid color without needing the
            # GitHub-only named image. Retain splash and switcher defaults.
            sections = package["contents/defaults"].split(b"\n\n")
            package["contents/defaults"] = b"\n\n".join(
                section for section in sections
                if not section.startswith((b"[kwinrc][org.kde.kdecoration2]", b"[Wallpaper]"))
            )
            if ids:
                meta = json.loads(package["metadata.json"])
                meta["X-KPackage-Dependencies"] = [
                    f"kns://{provider}.knsrc/api.kde-look.org/{ids[provider]}" for provider in PROVIDERS]
                package["metadata.json"] = (json.dumps(meta, indent=4) + "\n").encode()
            else:
                destination = out / "hold"
        archive(destination / f"Takt-{kind}.zip", package)
    icons = tree(share / "icons/Takt")
    icons["LICENSE"] = files["LICENSE"]
    archive(store / "Takt-Icons.zip", {"Takt/" + name: data for name, data in icons.items()})
    # The adoption command accepts an individual .colors file.
    for scheme in sorted((share / "color-schemes").glob("*.colors")):
        shutil.copyfile(scheme, store / scheme.name)
    for folder, title in (("Takt", "Signal"), ("TaktFolio", "Folio")):
        for image in (share / "wallpapers" / folder / "contents/images").glob("*.png"):
            shutil.copyfile(image, store / f"Takt-{title}-{image.name}")
    checksums(github)
    checksums(store)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--store-ids", type=Path, help="JSON with published KDE Store product IDs")
    parser.add_argument("--local", action="store_true", help="Keep published release artifacts untouched")
    args = parser.parse_args()
    ids = None
    if args.store_ids:
        ids = json.loads(args.store_ids.read_text())
        if set(ids) != set(PROVIDERS) or any(type(n) is not int or n < 1 for n in ids.values()) or len(set(ids.values())) != len(PROVIDERS):
            parser.error("Supply distinct positive product IDs for " + ", ".join(PROVIDERS))
    dest = ROOT / "dist" / ("desktop" if args.local else VERSION) / ("linked" if ids else "initial")
    with TemporaryDirectory() as tmp:
        stage = Path(tmp)
        build(stage, ids)
        dest.mkdir(parents=True, exist_ok=True)
        stale = [f for f in dest.rglob("*") if f.is_file() and not (stage / f.relative_to(dest)).is_file()]
        if stale:
            raise SystemExit(f"Move old files out of the output directory first: {stale}")
        shutil.copytree(stage, dest, dirs_exist_ok=True)
        shutil.copyfile(next((stage / "github").glob("*.zip")), ROOT / "Takt-Plasma6.zip")
    print(dest)


if __name__ == "__main__":
    main()
