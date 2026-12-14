"""Build the Takt terminal palette and both Kate themes from Konsole colors."""
from configparser import ConfigParser
from pathlib import Path
import json

share = Path(__file__).resolve().parents[1] / "share"
themes = share / "org.kde.syntax-highlighting/themes"
themes.mkdir(parents=True, exist_ok=True)


def rgb(value):
    return ",".join(str(n) for n in bytes.fromhex(value))


def terminal():
    # Index order follows ANSI black, red, green, yellow, blue, magenta, cyan, white.
    rows = {
        "": "161616 b31b22 146239 805100 175595 794475 00636b 565656",
        "Intense": "323232 c01c13 007039 925000 005fc0 943579 007179 606060",
        "Faint": "4a4a49 944246 41674e 755929 455d7b 76516f 396367 686866",
    }
    scheme = ["[General]\nDescription=Takt\nOpacity=1\nWallpaper="]
    for suffix, row in rows.items():
        colors = row.split()
        for name, value in [("Background", "ffffff"), ("Foreground", colors[0]), *enumerate(colors)]:
            key = f"Color{name}" if isinstance(name, int) else name
            scheme.append(f"[{key}{suffix}]\nColor={rgb(value)}")
    (share / "konsole/Takt.colorscheme").write_text("\n\n".join(scheme) + "\n")


def editor(name):
    palette = ConfigParser()
    palette.read(share / f"konsole/{name.replace(' ', '')}.colorscheme")

    def color(key):
        return "#" + bytes(map(int, palette[key]["Color"].split(","))).hex()

    ink, red, green, ochre, blue, plum, teal, muted = [color(f"Color{i}") for i in range(8)]
    paper = color("Background")
    if name == "Takt":
        accent, line, margin, selection = "#a51c13", "#f6f6f5", "#f3f3f1", "#f8d9d5"
    else:
        accent, line, margin, selection = "#70435f", "#f2eeef", "#f0ecec", "#ead9e4"

    colors = dict(
        BackgroundColor=paper, BracketMatching="#bce5df", CodeFolding="#dce6ef",
        CurrentLine=line, CurrentLineNumber=accent, IconBorder=margin,
        IndentationLine="#cecbca", LineNumbers=muted, MarkBookmark="#d4e5fa",
        MarkBreakpointActive="#ffc7c7", MarkBreakpointDisabled="#dedbd9",
        MarkBreakpointReached="#ffd9ae", MarkError="#ffd9d6", MarkExecution="#cdeccd",
        MarkWarning="#ffedbf", ModifiedLines=ochre, ReplaceHighlight="#baebcd",
        SavedLines=green, SearchHighlight="#ffe081", Separator="#cecbca",
        SpellChecking=red, TabMarker="#aaa6a5", TemplateBackground=line,
        TemplateFocusedPlaceholder="#cbdff8", TemplatePlaceholder="#ddebf7",
        TemplateReadOnlyPlaceholder=margin, TextSelection=selection, WordWrapMarker="#cecbca",
    )
    styles = {}

    def add(keys, foreground, **flags):
        for key in keys.split():
            styles[key] = {"text-color": foreground, "selected-text-color": ink, **flags}

    add("Normal Operator Variable", ink)
    add("Keyword ControlFlow", accent, bold=True)
    add("Function BuiltIn Extension", blue)
    add("DataType Attribute Annotation CommentVar", teal)
    add("String Char VerbatimString", green)
    add("SpecialChar SpecialString Constant Import Preprocessor", plum)
    add("Float BaseN DecVal", ochre)
    add("Comment Documentation Others", muted, italic=True)
    add("RegionMarker", muted, bold=True)
    add("Information", blue, bold=True)
    add("Warning", ochre, bold=True)
    add("Alert", red, bold=True)
    add("Error", red, underline=True)
    data = {
        "metadata": {"name": name, "revision": 1, "license": "SPDX-License-Identifier: MIT",
                     "copyright": ["SPDX-FileCopyrightText: Takt contributors"]},
        "editor-colors": colors, "text-styles": styles, "custom-styles": {},
    }
    (themes / (name.replace(" ", "") + ".theme")).write_text(json.dumps(data, indent=4) + "\n")


if __name__ == "__main__":
    terminal()
    editor("Takt")
    editor("Takt Plum")
