"""Generate the plum Takt folders. Run tools/carbon.py separately to update the compact icons."""
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1] / "share/icons/Takt"
marks = {
    "folder": "",
    "folder-desktop": "M21 28H43V43H21Z M32 43V47 M26 47H38",
    "folder-documents": "M24 25H35L40 30V48H24Z M35 25V31H40 M28 35H36 M28 39H36 M28 43H33",
    "folder-download": "M32 25V40 M24 32L32 40L40 32 M21 43V47H43V43",
    "folder-sound": "M28 43V29L41 26V40 M28 33L41 30 M28 43a4 3 0 1 1-8 0a4 3 0 1 1 8 0 M41 40a4 3 0 1 1-8 0a4 3 0 1 1 8 0",
    "folder-pictures": "M20 27H44V46H20Z M20 43L27 36L32 41L38 34L44 40 M31 32a2 2 0 1 1-4 0a2 2 0 1 1 4 0",
    "folder-publicshare": "M33 32a4 4 0 1 1-8 0a4 4 0 1 1 8 0 M20 47V44C20 36 38 36 38 44V47Z M37 29a4 4 0 0 1 0 7 M40 39Q45 40 45 46H42",
    "folder-templates": "M24 25H34L41 32V48H24Z M34 25V32H41",
    "folder-videos": "M20 27H44V47H20Z M25 27V47 M39 27V47 M20 32H25 M20 37H25 M20 42H25 M39 32H44 M39 37H44 M39 42H44",
}
for name, source in {"inode-directory": "folder", "user-desktop": "folder-desktop", "folder-downloads": "folder-download",
                     "folder-music": "folder-sound", "folder-public": "folder-publicshare",
                     "folder-video": "folder-videos", "folder-image": "folder-pictures"}.items():
    marks[name] = marks[source]


def generate():
    directory = ROOT / "places"
    directory.mkdir(parents=True, exist_ok=True)
    (ROOT / "index.theme").write_text("""[Icon Theme]
Name=Takt
Comment=Plum folders and IBM Carbon actions
Inherits=breeze
Directories=small,actions,status,places
FollowsColorScheme=true

[actions]
Context=Actions
Type=Scalable
Size=16
MinSize=12
MaxSize=32

[status]
Context=Status
Type=Scalable
Size=22
MinSize=12
MaxSize=64

[small]
Context=Places
Type=Scalable
Size=20
MinSize=12
MaxSize=44

[places]
Context=Places
Type=Scalable
Size=64
MinSize=45
MaxSize=256
""")
    for name, path in marks.items():
        glyph = f'<path d="{path}" stroke="#fff" stroke-width="2" fill="none"/>' if path else ""
        (directory / f"{name}.svg").write_text(f"""<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64">
<defs><linearGradient id="plum" x1="0%" y1="0%" x2="0%" y2="100%">
<stop stop-color="#86516f"/><stop offset="1" stop-color="#70405d"/>
</linearGradient></defs>
<path fill="#59354e" d="M2 6H22L28 12H62V56H2Z"/>
<path fill="url(#plum)" d="M2 20H22L28 16H62V58H2Z"/>
{glyph}
</svg>
""")


if __name__ == "__main__":
    generate()
