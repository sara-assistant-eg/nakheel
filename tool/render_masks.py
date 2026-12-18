"""Render the adaptive icon under the three launcher masks plus monochrome."""
import sys
sys.path.insert(0, '/downloads/nakheel/tool')
from PIL import Image, ImageDraw
import make_icons as m

SIZE = 220
GAP = 24
CANVAS = 108 * 4

fg = m.foreground(CANVAS)
mono = m.foreground(CANVAS, mono=True)


def masked(foreground, mask_fn, bg):
    img = Image.new('RGBA', (CANVAS, CANVAS), bg)
    img.alpha_composite(foreground)
    mask = Image.new('L', (CANVAS, CANVAS), 0)
    mask_fn(ImageDraw.Draw(mask), CANVAS)
    img.putalpha(mask)
    return img.resize((SIZE, SIZE), Image.LANCZOS)


def circle(d, s):
    d.ellipse([0, 0, s - 1, s - 1], fill=255)


def squircle(d, s):
    # iOS-like superellipse approximated with a heavy rounded rectangle
    d.rounded_rectangle([0, 0, s - 1, s - 1], radius=int(s * 0.44), fill=255)


def rounded_square(d, s):
    d.rounded_rectangle([0, 0, s - 1, s - 1], radius=int(s * 0.18), fill=255)


def full(d, s):
    d.rectangle([0, 0, s, s], fill=255)


GREEN = m.GREEN
sheet = Image.new('RGBA', (SIZE * 4 + GAP * 5, SIZE + GAP * 2 + 26), (246, 242, 234, 255))
tiles = [
    ('circle', masked(fg, circle, GREEN)),
    ('squircle', masked(fg, squircle, GREEN)),
    ('rounded', masked(fg, rounded_square, GREEN)),
    ('mono', masked(mono, circle, (40, 40, 40, 255))),
]
x = GAP
for name, tile in tiles:
    sheet.alpha_composite(tile, (x, GAP))
    x += SIZE + GAP
sheet.convert('RGB').save('/tmp/icon-masks.png')

# also the legacy (non-adaptive) icon at 48dp, as launchers show it in a list
legacy = m.art_on(48 * 8, 0.60, GREEN, rounded=0.20).resize((96, 96), Image.LANCZOS)
legacy.save('/tmp/icon-legacy.png')
print('renders written')
