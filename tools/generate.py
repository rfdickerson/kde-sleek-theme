"""Generate the installable KSvg nine-slice assets. Uses only the standard library."""
from pathlib import Path
from shutil import copyfile
import panel

SHARE = Path(__file__).resolve().parents[1] / 'share'
STYLE = SHARE / 'plasma/desktoptheme/takt'
ART = SHARE / 'plasma/plasmoids/org.takt.dashboard/contents/images'
ART.mkdir(exist_ok=True)

# The dashboard uses these same surfaces when hosted by another Plasma style.
surfaces = {'Background': 'f3f3f1', 'ButtonBackground': 'ffffff',
            'ViewBackground': 'ffffff', 'TooltipBackground': 'ffffff'}


def palette(name='Takt', filename='Takt', accent='d52418', deep='a51c13', hover='e85b51'):
    text = f"""[General]
ColorScheme={filename}
Name={name}
shadeSortColumn=true

[KDE]
contrast=6

[WM]
activeBackground=243,243,241
activeForeground=22,22,22
activeBlend=243,243,241
inactiveBackground=243,243,241
inactiveForeground=82,82,82
inactiveBlend=243,243,241

[ColorEffects:Disabled]
ContrastAmount=0.58
ContrastEffect=1
IntensityAmount=0.1
IntensityEffect=2

[ColorEffects:Inactive]
ChangeSelectionColor=true
Enable=false
"""
    # Plasma reads this file on top of kdeglobals. Keep selection colors
    # and accent-dependent focus/hover roles inherited from the user.
    style = text
    for group, base, alternate in [
        ('Window', surfaces['Background'], 'e5e5e3'), ('View', surfaces['ViewBackground'], 'f6f6f5'),
        ('Button', surfaces['ButtonBackground'], 'e5e5e3'), ('Tooltip', surfaces['TooltipBackground'], 'f3f3f1'),
        ('Selection', accent, deep), ('Complementary', surfaces['ButtonBackground'], 'e5e5e3'),
        ('Header', surfaces['Background'], 'e5e5e3'), ('Header][Inactive', surfaces['Background'], 'e5e5e3')
    ]:
        selected = group == 'Selection'
        section = f'\n[Colors:{group}]\n'
        for key, value in dict(BackgroundNormal=base, BackgroundAlternate=alternate,
                               ForegroundNormal='ffffff' if selected else '161616',
                               ForegroundInactive='dae4ed' if selected else '525252',
                               ForegroundLink='ffffff' if selected else deep,
                               ForegroundVisited='f4dbff' if selected else '694357',
                               ForegroundNegative='ffbdb9' if selected else 'da1e28',
                               ForegroundNeutral='ffe6b7' if selected else '8a3800',
                               ForegroundPositive='b8ffcd' if selected else '0e6027',
                               DecorationFocus=accent, DecorationHover=hover).items():
            section += key + '=' + ','.join(map(str, bytes.fromhex(value))) + '\n'
        text += section
        if not selected:
            style += ''.join(line for line in section.splitlines(True) if not line.startswith('Decoration'))
    if filename == 'Takt':
        (STYLE / 'colors').write_text(style)
    (SHARE / 'color-schemes' / f'{filename}.colors').write_text(text)


def rect(x, y, w, h, fill, extra=''):
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="{fill}" {extra}/>'


# Only the highlight pair is substituted by KSvg at render time.
roles = {'Highlight': 'd52418', 'HighlightedText': 'ffffff'}


def paint(code, attr='fill'):
    color, _, alpha = code.partition('/')
    if color in roles:
        result = f'class="ColorScheme-{color}" {attr}="currentColor"'
    elif color == '-':
        result = f'{attr}="none"'
    else:
        result = f'{attr}="#{surfaces.get(color, color)}"'
    return result + (f' {attr}-opacity="{alpha}"' if alpha else '')


line = 'd2d2cf'
edge = '858582'
track = 'dededb'
ring = 'Highlight'


class Sheet:
    def __init__(self):
        self.parts = []
        self.y = 0

    def hint(self, name, w=2, h=2):
        self.parts.append(rect(76, self.y, w, h, '#ff00cc', f'id="{name}"'))
        self.y += h + 1

    def frame(self, prefix, fill, edge=None, margin=None, weight=1, shade_fill=False, rule=None):
        """Flat square nine-slice frame. Padding is independent of stroke width."""
        pre = prefix + '-' if prefix else ''
        size = 12
        for row, v in enumerate(('top', '', 'bottom')):
            for col, u in enumerate(('left', '', 'right')):
                name = pre + (v + u or 'center')
                x, y = [0, weight, weight+size][col], [0, weight, weight+size][row]
                w, h = (weight if u else size), (weight if v else size)
                color = edge if edge and (u or v) else fill
                if rule and rule[0] in (u, v) and not (rule[0] == 'bottom' and u):
                    color = rule[1]
                geometry = f'x="{x}" y="{self.y+y}" width="{w}" height="{h}"'
                if shade_fill and row:
                    # Share the gradient across each row of the nine-slice frame.
                    # Solid matching endpoints keep the joins invisible.
                    shade = 'fill="url(#fill-shade)"' if row == 1 else 'fill="#000" fill-opacity=".12"'
                    self.parts.append(f'<g id="{name}"><rect {geometry} {paint(color)}/>'
                                      f'<rect {geometry} {shade}/></g>')
                else:
                    self.parts.append(f'<rect id="{name}" {geometry} {paint(color)}/>')
        self.y += size + 2 * weight + 4
        if margin is not None:
            # KSvg reads horizontal and vertical padding from separate hints.
            mx, my = margin if isinstance(margin, tuple) else (margin, margin)
            for edge in ('left', 'right'):
                self.hint(pre+'hint-'+edge+'-margin', mx, 2)
            for edge in ('top', 'bottom'):
                self.hint(pre+'hint-'+edge+'-margin', 2, my)

    def outlined(self, name, shape, fill, edge):
        outline = shape.format('fill="none" ' + paint(edge, 'stroke'))
        self.parts.append(f'<g id="{name}">' + shape.format(paint(fill)) + outline + '</g>')

    def handle(self, name, fill, edge, height):
        shape = f'<rect x="1" y="{self.y}" width="18" height="{height}" {{}}/>'
        self.outlined(name, shape, fill, edge)
        self.y += height + 4

    def save(self, path):
        path = STYLE / (path + '.svg')
        path.parent.mkdir(exist_ok=True, parents=True)
        body = '\n'.join(self.parts)
        css = ''.join(f'.ColorScheme-{role} {{ color: #{value}; }}\n'
                      for role, value in roles.items() if f'ColorScheme-{role}"' in body)
        defs = f'<style id="current-color-scheme" type="text/css">\n{css}</style>\n' if css else ''
        if 'url(#fill-shade)' in body:
            defs += ('<linearGradient id="fill-shade" x2="0" y2="1">'
                     '<stop stop-color="#000" stop-opacity="0"/>'
                     '<stop offset="1" stop-color="#000" stop-opacity=".12"/>'
                     '</linearGradient>\n')
        path.write_text(f'<svg xmlns="http://www.w3.org/2000/svg" width="128" height="{self.y+2}">\n'
                        '<defs>\n' + defs + '</defs>\n' + body + '\n</svg>\n')


def panels():
    for path, margin, fill in [('widgets/background', 16, 'ViewBackground'),
                               ('widgets/panel-background', 5, 'Background'),
                               ('dialogs/background', 14, 'ViewBackground'),
                               ('widgets/tooltip', (12, 8), 'TooltipBackground')]:
        s = Sheet()
        s.hint('hint-stretch-borders')
        s.frame('', fill, line, margin)
        s.frame('mask', '000000')
        s.frame('shadow', '-', '000000/.06', 1)
        if 'panel-' in path:
            s.frame('thick', fill, line, 5)
        s.save(path)
        for variant in ('solid/', 'opaque/', 'translucent/'):
            s.save(variant+path)
        if path == 'widgets/background':
            s.save('widgets/translucentbackground')


def controls():
    s = Sheet()
    s.frame('normal', 'ButtonBackground', edge, (12, 7))
    s.frame('pressed', 'e5e5e3', ring, (12, 7), 2)
    s.frame('mask-normal', '000000')
    s.frame('shadow', '-')
    s.frame('hover', '000000/.04', '161616', 1)
    s.frame('focus', '-', ring, 2, 2)
    s.frame('toolbutton-hover', '000000/.06', margin=(8, 4))
    s.frame('toolbutton-focus', '-', ring, (8, 4), 2)
    s.frame('toolbutton-pressed', 'Highlight/.12', ring, (8, 6))
    s.save('widgets/button')

    s = Sheet()
    s.hint('hint-tile-center')
    s.hint('hint-bar-size', 6, 6)
    s.frame('bar-inactive', track, margin=1)
    s.frame('bar-active', 'Highlight', margin=1, shade_fill=True)
    s.save('widgets/bar_meter_horizontal')
    s.save('widgets/bar_meter_vertical')

    s = Sheet()
    s.hint('hint-focus-over-base')
    s.frame('base', 'ViewBackground', edge, (10, 7))
    s.frame('hover', '-', '161616', 1)
    for prefix in ('focus', 'focusframe'):
        # Plasma extends overlays by their margin hints. Keep the accent
        # aligned with the field by omitting its outer corner slices.
        s.frame(prefix, '-', '-', 3, 3, rule=('bottom', ring))
    s.save('widgets/lineedit')

    s = Sheet()
    s.frame('case', 'ViewBackground', margin=6)
    s.frame('inset', 'ViewBackground', margin=4)
    s.frame('raised', 'ButtonBackground', line, 5)
    s.frame('sunken', 'Background', line, 5)
    s.frame('plain', '-', line, 4)
    s.save('widgets/frame')

    s = Sheet()
    for name in ('header', 'footer'):
        s.frame(name, 'Background', margin=(12, 8))
    s.save('widgets/plasmoidheading')
    s = Sheet()
    s.frame('', 'Background', margin=(10, 6))
    s.save('widgets/toolbar')

    for name in ('listitem', 'viewitem', 'menubaritem', 'pager'):
        s = Sheet()
        s.frame('normal', track if name == 'pager' else '-', margin=(8, 6))
        if name == 'viewitem':
            # Milou uses the hover frame for its keyboard selection as well.
            s.frame('hover', 'Highlight/.13', margin=(8, 4), weight=3, rule=('left', ring))
            s.frame('selected+hover', 'Highlight', margin=(8, 4))
        else:
            s.frame('hover', '000000/.06', margin=(8, 4))
        s.frame('section', 'Background', margin=(8, 6))
        for prefix in ('pressed', 'selected', 'active'):
            s.frame(prefix, 'Highlight', margin=(8, 6))
        s.save('widgets/'+name)

    s = Sheet()
    for orientation in ('', 'north-', 'east-', 'west-'):
        for name, fill, border in [('normal', 'ffffff', line), ('minimized', '000000/.04', None),
                                   ('focus', 'Highlight/.10', ring), ('hover', 'e5e5e3', edge),
                                   ('attention', 'ffebbc', 'bb751c'), ('progress', 'Highlight/.25', None)]:
            s.frame(orientation+name, fill, border, 4, 2 if name == 'focus' else 1)
    s.save('widgets/tasks')

    s = Sheet()
    s.parts = [rect(0, 0, 16, 1, '#'+line, 'id="horizontal-line"'),
               rect(0, 4, 1, 16, '#'+line, 'id="vertical-line"')]
    s.y = 20
    s.save('widgets/line')

    s = Sheet()
    s.hint('hint-scrollbar-size', 8, 8)
    for axis in ('horizontal', 'vertical'):
        s.frame('background-' + axis, '-')
    for prefix, color, inset in [('slider', edge, 3), ('mouseover-slider', '161616', 2)]:
        s.frame(prefix, color)
        for side in ('left', 'right', 'top', 'bottom'):
            s.hint(f'{prefix}-hint-{side}-inset', inset, inset)
    s.save('widgets/scrollbar')

    s = Sheet()
    s.hint('hint-handle-size', 18, 18)
    s.frame('groove', track, margin=3)
    s.frame('groove-highlight', 'Highlight', margin=3, shade_fill=True)
    for axis in ('horizontal', 'vertical'):
        for kind, color, border in [('handle', '161616', '161616'), ('hover', '-', ring),
                                    ('focus', '-', ring), ('shadow', '-', '-')]:
            s.handle(f'{axis}-slider-{kind}', color, border, 18)
    s.save('widgets/slider')

    s = Sheet()
    s.hint('hint-bar-size', 40, 18)
    s.hint('hint-tile-center')
    s.frame('inactive', track, edge, 3)
    s.frame('active', 'Highlight', margin=2)
    for kind, color, border in [('', 'ffffff', '161616'), ('-hover', 'ffffff', ring),
                                ('-pressed', 'e5e5e3', ring), ('-shadow', '-', '-'),
                                ('-focus', '-', ring)]:
        s.handle('handle'+kind, color, border, 20)
    s.save('widgets/switch')

    s = Sheet()
    s.hint('hint-size', 18, 18)
    for kind, color, border in [('normal', 'ffffff', edge), ('checked', 'Highlight', ring),
                                ('hover', '-', ring), ('shadow', '-', '-'), ('focus', '-', ring)]:
        radius = 5 if kind == 'checked' else 8
        shape = f'<circle cx="10" cy="{s.y+10}" r="{radius}" {{}}/>'
        s.outlined(kind, shape, color, border)
        s.y += 22
    s.save('widgets/radiobutton')

    s = Sheet()
    s.parts = [f'<g id="checkbox"><rect width="16" height="16" {paint("Highlight")}/>'
               f'<path d="M3 8L7 12L13 4" {paint("HighlightedText", "stroke")} stroke-width="2" fill="none"/></g>',
               f'<circle id="radiobutton" cx="8" cy="28" r="5" {paint("Highlight")}/>']
    s.y = 38
    s.save('widgets/checkmarks')


if __name__ == '__main__':
    palette()
    palette('Takt Plum', 'TaktPlum', '70435f', '59364e', '86516f')
    palette('Takt Rose', 'TaktRose', 'af1d66', '85184f', 'c22f7a')
    palette('Takt Blue', 'TaktBlue', '1856bd', '17458e', '326dcc')
    palette('Takt Graphite', 'TaktGraphite', '393939', '252525', '565656')
    # KWin and the dashboard must each work when installed independently.
    copyfile(ART.parent / 'ui/Contrast.js', SHARE / 'kwin/tabbox/org.takt.switcher/contents/ui/Contrast.js')
    panels()
    controls()
    for path in STYLE.rglob('panel-background.svg'):
        path.write_bytes(panel.panel(path.read_bytes()))
    tasks = SHARE / 'plasma/plasmoids/org.takt.folio.tray/contents/images/tasks.svg'
    tasks.write_bytes(panel.tasks((STYLE / 'widgets/tasks.svg').read_bytes()))
    for asset in ('button', 'bar_meter_horizontal', 'frame'):
        copyfile(STYLE / f'widgets/{asset}.svg', ART / f'{asset}.svg')
