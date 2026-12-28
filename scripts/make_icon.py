#!/usr/bin/env python3
"""Write every SVG copy of the Airwell icon from one drawing.

The icon is a small scene: a dawn sky, a low sun with one breath ring, three ridges of morning air,
and the wind mark in white. Run this after changing the drawing; the PNG copies are made from
brand/icon-tile.svg (see brand/BRAND.md).
"""
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

# The wind mark: three lines of moving air. Also brand/mark.svg, in one ink.
GLYPH = ('<path d="M232 372H596a96 96 0 1 0-96-96"/>'
         '<path d="M232 540H764a96 96 0 1 1-96 96"/>'
         '<path d="M232 708H468"/>')

DEFS = '''<defs>
<linearGradient id="sky" x1="0" y1="0" x2="0" y2="1">
<stop offset="0" stop-color="#0b3f9e"/><stop offset=".34" stop-color="#1f6fe0"/><stop offset=".6" stop-color="#6db4ff"/><stop offset=".76" stop-color="#ffd9a0"/><stop offset=".86" stop-color="#ffb65c"/>
</linearGradient>
<radialGradient id="glow" cx="350" cy="826" r="430" gradientUnits="userSpaceOnUse">
<stop offset="0" stop-color="#fff3d6" stop-opacity=".95"/><stop offset=".45" stop-color="#ffd28a" stop-opacity=".45"/><stop offset="1" stop-color="#ffd28a" stop-opacity="0"/>
</radialGradient>
<linearGradient id="r1" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#8fc3ff"/><stop offset="1" stop-color="#4c8fee"/></linearGradient>
<linearGradient id="r2" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#4a8df0"/><stop offset="1" stop-color="#1c5fd0"/></linearGradient>
<linearGradient id="r3" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#1b56c4"/><stop offset="1" stop-color="#0a3486"/></linearGradient>
</defs>'''

SCENE = '''<rect width="1024" height="1024" fill="url(#sky)"/>
<rect width="1024" height="1024" fill="url(#glow)"/>
<circle cx="350" cy="826" r="198" fill="none" stroke="#fff6e0" stroke-opacity=".55" stroke-width="10"/>
<circle cx="350" cy="826" r="130" fill="#fff6e0"/>
<path d="M0 800C170 850 340 860 540 806S860 730 1024 764V1024H0Z" fill="url(#r1)"/>
<path d="M0 874C200 900 380 920 580 884S880 830 1024 850V1024H0Z" fill="url(#r2)"/>
<path d="M0 948C220 960 420 976 640 950S900 920 1024 930V1024H0Z" fill="url(#r3)"/>
<g fill="none" stroke="#fff" stroke-width="76" stroke-linecap="round" stroke-linejoin="round" transform="translate(92 6) scale(.8)">''' + GLYPH + '</g>'


def svg(size, rx, clip=True):
    head = f'<svg xmlns="http://www.w3.org/2000/svg" width="{size}" height="{size}" viewBox="0 0 1024 1024">'
    if not rx:
        return head + DEFS + SCENE + '</svg>\n'
    return (head + DEFS.replace('</defs>', f'<clipPath id="tile"><rect width="1024" height="1024" rx="{rx}"/></clipPath></defs>')
            + '<g clip-path="url(#tile)">' + SCENE + '</g></svg>\n')


def main():
    out = {
        'icon.svg': svg(200, 230),             # README
        'web/icon.svg': svg(200, 230),         # the site
        'web/favicon.svg': svg(64, 230),
        'brand/icon-tile.svg': svg(1024, 0),   # square, the App Store cuts its own corners
        'web/brand/icon-tile.svg': svg(1024, 0),
    }
    for name, text in out.items():
        (ROOT / name).write_text(text)
    mark = ('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024"><g fill="none" stroke="currentColor" '
            'stroke-width="72" stroke-linecap="round" stroke-linejoin="round">' + GLYPH + '</g></svg>\n')
    for name in ('brand/mark.svg', 'web/mark.svg', 'web/brand/mark.svg'):
        (ROOT / name).write_text(mark)
    print('wrote', len(out) + 3, 'files')


if __name__ == '__main__':
    main()
