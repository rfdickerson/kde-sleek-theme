"""Render Signal with a quiet central area for Plasma's clock and unlock controls."""
from pathlib import Path
from PIL import Image, ImageDraw

root = Path(__file__).resolve().parents[1] / "share"
paper, ink, red, grey = "#e4e4e1", "#191918", "#d52418", "#cacac6"
for width, height in [(3840, 2160), (2160, 3840)]:
    image = Image.new("RGB", (width * 2, height * 2), paper)
    draw = ImageDraw.Draw(image)
    unit = min(image.size) / 12
    def box(x, y, w, h):
        return tuple(round(i * unit) for i in (x, y, x+w, y+h))
    x, y = image.width / unit, image.height / unit
    draw.ellipse(box(-2, y-5, 6, 6), red)
    draw.rectangle(box(1, y-2, 3, 2), ink)
    draw.pieslice(box(1, y-5, 6, 6), 180, 270, "#ffffff")
    draw.rectangle(box(x-3, 0, 3, 3), grey)
    draw.ellipse(box(x-3, 1, 2, 2), ink)
    for i in range(12):
        draw.rectangle(box(x-1, i/4, 1, 0.125), red)
    result = image.resize((width, height), Image.Resampling.LANCZOS)
    result.save(root / f"wallpapers/Takt/contents/images/{width}x{height}.png")
    if width > height:
        result.save(root / "sddm/themes/takt/Signal.png")
        result.thumbnail((480, 270))
        result.save(root / "wallpapers/Takt/contents/screenshot.png")
