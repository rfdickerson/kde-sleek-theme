"""Compare sRGB palette tokens and Takt controls. Run from the repository root."""
from configparser import ConfigParser
from pathlib import Path
import os


def color(value):
    if ',' in value:
        return '#' + bytes(map(int, value.split(','))).hex()
    return value.lower()


def luminance(value):
    def linear(channel):
        c = channel / 255
        return c / 12.92 if c <= .04045 else ((c + .055) / 1.055) ** 2.4
    return sum(weight * linear(channel) for weight, channel in
               zip((.2126, .7152, .0722), bytes.fromhex(value[1:])))


def ratio(a, b):
    low, high = sorted((luminance(a), luminance(b)))
    return (high + .05) / (low + .05)


def indicator(accent, surface):
    # Independent exhaustive reference for the runtime binary searches.
    for scale in range(256, -1, -1):
        shade = "#" + bytes((x * scale + 128) // 256 for x in bytes.fromhex(accent[1:])).hex()
        if ratio(shade, surface) >= 3:
            return shade
    raise ValueError("Expected a light Takt surface")


def read(path):
    data = ConfigParser(interpolation=None, strict=False)
    with path.open() as source:
        data.read_file(source)
    return data


def main():
    schemes = Path("share/color-schemes")
    config = Path(os.getenv("XDG_CONFIG_HOME") or Path.home() / ".config")
    current = read(config / "kdeglobals")
    palettes = [("Breeze Light", read(Path("/usr/share/color-schemes/BreezeLight.colors"))),
                ("Current " + current["General"]["ColorScheme"], current)]
    palettes.extend((p.stem, read(p)) for p in sorted(schemes.glob("Takt*.colors")))
    print("# Takt contrast audit\n")
    print("Generated with `python3 tools/contrast.py`. Ratios use linearized sRGB and unrounded "
          "values for decisions. **Bold** means below the target. File palettes are compared "
          "before application overrides. Current uses the saved KDE settings.\n")
    print("| Pair | Target | " + " | ".join(name for name, _ in palettes) + " |")
    print("|---|---:" + "|---:" * len(palettes) + "|")
    for group, role, label in [
        ("View", "ForegroundNormal", "Body text"),
        ("Window", "ForegroundInactive", "Secondary text"),
        ("View", "ForegroundLink", "Links"),
        ("View", "ForegroundNegative", "Error text"),
        ("View", "ForegroundNeutral", "Warning text"),
        ("View", "ForegroundPositive", "Success text"),
        ("Selection", "ForegroundNormal", "Selected text"),
        ("View", "DecorationFocus", "Focus on view"),
        ("Window", "DecorationFocus", "Focus on panel"),
        ("View", "DecorationHover", "Hover on view"),
    ]:
        target = 3 if role.startswith("Decoration") else 4.5
        cells = []
        for _, data in palettes:
            section = data["Colors:" + group]
            value = ratio(color(section[role]), color(section["BackgroundNormal"]))
            cells.append(f"**{value:.2f}**" if value < target else f"{value:.2f}")
        print(f"| {label} | {target} | " + " | ".join(cells) + " |")

    print("\n## Takt control surfaces\n")
    highlight = color(current["Colors:Selection"]["BackgroundNormal"])
    print(f"Calculated from the KDE highlight {highlight}. The meter uses the light end of its gradient. "
          "Qt controls require the Takt widget style. Thresholds apply to the unrounded ratios.\n")
    print("| Corrected control | Before | Shade | Background | After |\n|---|---:|---|---|---:|")
    for label, surface in [
        ("Qt focus ring against panel", "#f3f3f1"),
        ("Dashboard plot and Alt+Tab on white", "#ffffff"),
        ("Dashboard meter and Dolphin selection stripe", "#dededb"),
        ("Qt progress bar", "#d2d2cf"),
    ]:
        shade = indicator(highlight, surface)
        print(f"| {label} | {ratio(highlight, surface):.2f} | {shade} | {surface} | "
              f"{ratio(shade, surface):.3f} |")

    print("\nOther controls, including static assets that use the unmodified highlight.\n")
    print("| Pair | Foreground | Background | Ratio | Target | Result |\n|---|---|---|---:|---:|---|")
    for label, fg, bg, target in [
        ("Plasma focus underline and Konsole tab rule", highlight, "#ffffff", 3),
        ("Plasma SVG meter against track", highlight, "#dededb", 3),
        ("Field border on white", "#858582", "#ffffff", 3),
        ("Scrollbar on panel", "#858582", "#f3f3f1", 3),
        ("Inactive title text", "#525252", "#f3f3f1", 4.5),
        ("Tooltip text", "#161616", "#ffffff", 4.5),
    ]:
        value = ratio(fg, bg)
        print(f"| {label} | {fg} | {bg} | {value:.2f} | {target} | "
              f"{'Pass' if value >= target else 'Below target'} |")
    print("\n## Editor and terminal\n")
    import json
    for name in ("Takt", "TaktPlum"):
        terminal = read(Path(f"share/konsole/{name}.colorscheme"))
        bg = color(terminal["Background"]["Color"])
        ansi = min(ratio(color(terminal[k]["Color"]), bg) for k in terminal if k.startswith("Color"))
        kate = json.loads(Path(f"share/org.kde.syntax-highlighting/themes/{name}.theme").read_text())
        syntax = min(ratio(style["text-color"], kate["editor-colors"]["BackgroundColor"])
                     for style in kate["text-styles"].values())
        print(f"- {name} minimum on default paper — Konsole ANSI {ansi:.2f}:1, Kate syntax {syntax:.2f}:1.")


if __name__ == "__main__":
    main()
