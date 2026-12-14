"""Generate Plasma panel shadow slices and the dark task backgrounds."""
from xml.etree import ElementTree as ET

SVG = 'http://www.w3.org/2000/svg'
ET.register_namespace('', SVG)


def panel(data):
    svg = ET.fromstring(data)
    defs = svg.find('{*}defs')
    for item in list(svg):
        if item.get('id', '').startswith('shadow-'):
            svg.remove(item)

    # KWin assembles the eight shadow slices outside the panel. At a screen
    # edge only the inward-facing side is shown. Match corner and side fades.
    depth = 14
    svg.set('height','200')
    for row, v in enumerate(('top', '', 'bottom')):
        for col, h in enumerate(('left', '', 'right')):
            name = v+h or 'center'
            x, y = col*16, 128+row*16
            size = dict(x=str(x), y=str(y), width=str(depth), height=str(depth))
            if not (v or h):
                ET.SubElement(svg,'rect',id='shadow-center',fill='none',**size)
                continue
            innerX, innerY = str(int(h=='left')), str(int(v=='top'))
            if v and h:
                grad = ET.SubElement(defs,'radialGradient',id='fade-'+name,
                                     cx=innerX, cy=innerY, r='1')
            else:
                grad = ET.SubElement(defs,'linearGradient',id='fade-'+name,
                                     x1=innerX, y1=innerY, x2=str(int(h=='right')), y2=str(int(v=='bottom')))
            for offset, alpha in [('0','.30'),('.18','.19'),('.5','.075'),('1','0')]:
                ET.SubElement(grad,'stop',offset=offset,**{'stop-color':'#18131a','stop-opacity':alpha})
            ET.SubElement(svg,'rect',id='shadow-'+name,fill='url(#fade-'+name+')',**size)
    for i, side in enumerate(('top','bottom','left','right')):
        for j, hint in enumerate(('margin','inset')):
            ET.SubElement(svg,'rect',id=f'shadow-hint-{side}-{hint}',x=str(60+i*16),y=str(128+j*16),
                          width=str(depth if i>=2 else 2),height=str(depth if i<2 else 2),fill='#ff00cc')
    return ET.tostring(svg, encoding='utf-8')


def tasks(data):
    svg = ET.fromstring(data)
    for item in svg.findall('{*}rect'):
        name = item.get('id','')
        if 'hint-' in name:
            continue
        item.attrib.pop('class', None)
        item.attrib.pop('fill-opacity', None)
        if 'focus-' in name:
            if 'bottom' in name:
                item.set('class', 'ColorScheme-Highlight')
                item.set('fill', 'currentColor')
            else:
                item.set('fill', '#000000')
                item.set('fill-opacity', '.19')
        elif 'hover-' in name or 'attention-' in name:
            item.set('fill', '#000000' if 'hover-' in name else '#854201')
            if 'hover-' in name:
                item.set('fill-opacity', '.12')
        else:
            item.set('fill', '#ffffff')
            item.set('fill-opacity', '0')
    return ET.tostring(svg, encoding='utf-8')
