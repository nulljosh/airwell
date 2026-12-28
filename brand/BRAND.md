# Airwell brand kit

Airwell is a quiet minute for your breath. Its picture is dawn: a low sun, one breath ring, three ridges of morning air.
The page version of this kit is `web/brand/index.html` (airwell.jaybulb.com/brand).

## Icon and mark
- The icon is the dawn scene with the white wind mark. `python3 scripts/make_icon.py` draws every SVG copy; change the drawing there.
- PNG copies (App Store, Mac, touch icon, `Airwell.icon`) are rendered from `brand/icon-tile.svg` at 1024. Mac copies are rounded with a 100 px margin; the iPhone one is square with no alpha.
- `mark.svg` is the wind mark alone in `currentColor`, for one-ink use.
- Clear space: one stroke width. Smallest size 16 px. No text on the icon.

## Colour
| Role | Value |
|---|---|
| Accent (actions, links) | `#0a62d8`, dark mode `#4da3ff` |
| Sky | `#0b3f9e` `#1f6fe0` `#6db4ff` |
| Dawn and sun | `#ffd9a0` `#ffb65c` `#fff6e0`, gold `#ffd28a` |
| Ridges | `#79b4fb` `#2f74e0` `#0a3486` |
| Text | `#1d1d1f` light, `#f5f5f7` dark |
| Background | `#ffffff` light, `#000000` dark |

Gold and dawn belong to the art and to large words over the dark sky, never to buttons. No beige, brown or purple.

## Type and shape
- The system font. Scale 34/41 bold, 22/28, 17/24, 15/20, 13/18; headlines on the site go up to 80.
- Space on the 8 point grid: 4, 8, 12, 16, 24, 32, 48, 64, 96.
- Radii: cards 28, windows 20, controls fully round, icon 22.5 percent.
- Controls are 48 points tall. Focus is a 4 point ring of the accent.

## Motion
The sun ring breathes in box time: 4 in, 4 hold, 4 out, 4 hold. Ridges drift slowly. Both stop under reduced motion.

## Words
Plain and calm. "A quiet minute for your breath." Say what happens: "a circle does the counting". No health claims.
