"""Export IBM Carbon icons from the pinned npm archive, without running package code."""
import base64
import hashlib
import json
from pathlib import Path
import sys
import tarfile
from xml.etree import ElementTree as ET

SHARE = Path(__file__).resolve().parents[1] / "share"
THEME = SHARE / "icons/Takt"
WIDGET = SHARE / "plasma/plasmoids/org.takt.dashboard/contents/images"
ARCHIVE = "https://registry.npmjs.org/@carbon/icons/-/icons-11.93.0.tgz"
DIGEST = "4bHefe+RadNACGH3cZuW6e8p6jOEHLV3K1SYn2LfJXXhwI9fHCQKB8n7jN/N9tFXeBier/3xU+ZQi45Ua04Oag=="
ACTIONS = {
    "document-new": "document--add", "document-print": "printer", "tab-new": "new-tab",
    "zoom-in": "zoom--in", "zoom-out": "zoom--out", "zoom-fit-best": "fit-to-screen",
    "list-remove": "subtract", "dialog-ok": "checkmark", "dialog-cancel": "close",
    "help-about": "information", "help-contents": "help", "view-more": "overflow-menu--vertical",
    "question": "help", "window-pin": "pin",
    "edit-clear-locationbar-rtl": "close", "edit-clear-locationbar-ltr": "close",
    "go-previous": "arrow--left", "go-next": "arrow--right", "go-up": "arrow--up",
    "go-down": "arrow--down", "go-home": "home", "edit-find": "search", "search": "search",
    "application-menu": "menu", "view-refresh": "renew", "view-filter": "filter",
    "view-list-icons": "grid", "view-list-details": "list--bulleted", "view-split-left-right": "split-screen",
    "folder-new": "folder--add", "document-open": "folder--open", "document-save": "save",
    "edit-copy": "copy", "edit-cut": "cut", "edit-paste": "paste", "edit-rename": "edit",
    "edit-delete": "trash-can", "user-trash": "trash-can", "edit-undo": "undo", "edit-redo": "redo",
    "configure": "settings", "window-close": "close", "tab-close": "close", "list-add": "add",
    "arrow-right": "chevron--right", "arrow-left": "chevron--left",
    "arrow-down": "chevron--down", "arrow-up": "chevron--up",
}
PLACES = {
    "user-home": "home", "user-desktop": "screen", "desktop": "screen", "folder-desktop": "screen",
    "folder": "folder", "inode-directory": "folder", "folder-documents": "document",
    "folder-download": "download", "folder-downloads": "download", "folder-music": "music",
    "folder-sound": "music", "folder-image": "image", "folder-pictures": "image", "folder-video": "video",
    "folder-videos": "video", "folder-public": "folder--shared", "folder-publicshare": "folder--shared",
    "folder-templates": "document--multiple-01", "network-workgroup": "network--3",
    "network-server": "bare-metal-server", "folder-network": "network--3", "folder-remote": "network--3",
    "document-open-recent": "recently-viewed", "folder-recent": "time", "folder-favorites": "star",
    "drive-harddisk": "block-storage", "drive-harddisk-root": "block-storage",
    "drive-harddisk-encrypted": "locked", "drive-removable-media": "storage-pool",
    "drive-removable-media-usb": "storage-pool", "user-trash-full": "trash-can",
}
STATUS = {
    "brightness-high": "sun", "brightness-low": "brightness-contrast",
    **{f"network-wireless-{level}": "wifi" for level in range(0, 101, 20)},
    "audio-volume-muted": "volume--mute",
    "audio-volume-low": "volume--down",
    "audio-volume-medium": "volume--down",
    "audio-volume-high": "volume--up",
    "network-bluetooth": "bluetooth",
    "network-bluetooth-activated": "bluetooth",
    "network-bluetooth-inactive": "bluetooth--off",
    "notification-active": "notification--new",
    "notification-inactive": "notification",
    "notification-empty": "notification",
    "notification-disabled": "notification--off",
    "notifications-disabled": "notification--off",
    "notifications": "notification",
}
GLYPHS = {
    "calendar": "calendar", "monitor": "activity", "sun": "sun", "power": "battery--half",
    "wifi": "wifi", "music": "music", "lock": "locked", "wired": "network-interface",
    "list": "list", "shuffle": "shuffle", "repeat": "repeat", "play": "play--filled",
    "pause": "pause", "next": "skip--forward--filled", "previous": "skip--back--filled",
    "left": "chevron--left", "right": "chevron--right", "upload": "arrow--up", "download": "arrow--down",
    "warning": "warning--alt", "error": "error", "check": "checkmark--filled",
}


def export(archive, name, size, file):
    source = archive.extractfile(f"package/es/{name}/{size}.js").read().decode()
    icon = json.JSONDecoder(strict=False).raw_decode(source[source.index("= {")+2:])[0]
    attrs = {key: str(value) for key, value in icon["attrs"].items()}
    if file.startswith("edit-clear-locationbar-"):
        attrs["viewBox"] = "5 5 22 22"
    root = ET.Element("svg", attrs)
    root.append(ET.Comment(f" IBM Carbon {name.replace('--', '-')}, Copyright IBM Corp. 2016, 2023. Apache-2.0. Adapted for KDE. "))
    style = ET.SubElement(root, "style", id="current-color-scheme", type="text/css")
    style.text = ".ColorScheme-Text { color: #161616; }"
    group = ET.SubElement(root, "g", {"class": "ColorScheme-Text", "fill": "currentColor"})
    for part in icon["content"]:
        assert part["elem"] in {"path", "circle", "rect", "polygon"} and "content" not in part
        ET.SubElement(group, part["elem"], {k: str(v) for k, v in part["attrs"].items()})
    if name == "wifi" and file.startswith("network-wireless-"):
        # Carbon draws a dot and three arcs from the center out. Dim partial
        # arcs to preserve the six strength levels reported by Plasma.
        level = int(file.rsplit("-", 1)[1])
        for shape, opacity in zip(group, {
            0: (1, .16, .16, .16), 20: (1, .6, .16, .16),
            40: (1, 1, .16, .16), 60: (1, 1, 1, .16),
            80: (1, 1, 1, .55), 100: (1, 1, 1, 1)
        }[level], strict=True):
            shape.set("opacity", str(opacity))
    if file == "audio-volume-low":
        # The first path in the pinned volume-down glyph is the sound wave.
        group.remove(group[0])
    if file == "network-bluetooth-activated":
        for x in (4, 28):
            ET.SubElement(group, "circle", cx=str(x), cy="16", r="2")
    return ET.tostring(root, encoding="unicode") + "\n"


TRAY = SHARE / "plasma/plasmoids/org.takt.folio.tray/contents/images"
PANEL_ICONS = {
    "1password": "keychain", "chatgpt": "chat", "chrome": "globe",
    "dolphin": "folder", "discover": "shopping--bag", "settings": "settings--adjust",
    "kate": "code", "konsole": "terminal", "update-high": "update-now",
    "update-medium": "cloud--download", "update-low": "download",
    "update-busy": "renew", "update-none": "update-complete", "application": "application",
}


def generate(path):
    if hashlib.sha512(path.read_bytes()).digest() != base64.b64decode(DIGEST):
        raise SystemExit(f"Expected the unmodified archive from {ARCHIVE}")
    with tarfile.open(path) as archive:
        for directory, icons, size in [(THEME/"actions", ACTIONS, 16), (THEME/"small", PLACES, 20),
                                       (THEME/"status", STATUS, 20), (WIDGET/"carbon", GLYPHS, 20),
                                       (TRAY, PANEL_ICONS, 20)]:
            directory.mkdir(parents=True, exist_ok=True)
            for file, name in icons.items():
                svg = export(archive, name, size, file)
                (directory / (file + ".svg")).write_text(svg)
                if directory.parent == THEME:
                    (directory / (file + "-symbolic.svg")).write_text(svg)
        for directory in (THEME, WIDGET/"carbon", TRAY):
            (directory/"LICENSE-Carbon.txt").write_bytes(archive.extractfile("package/LICENSE").read())
            (directory/"NOTICE-Carbon.txt").write_text(
                f"IBM Carbon icons, Copyright IBM Corp. 2016, 2023. Apache-2.0.\nSource: {ARCHIVE}\n"
                "Takt converts the supplied SVG descriptions to static icons with KDE palette support and local names.\n")


if __name__ == "__main__":
    generate(Path(sys.argv[1]))
