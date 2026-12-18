"""Generate the نخيل Android icon set from the scanned-date mark (vector re-draw).

Source of truth: the mark as defined in the design SVG (1024x1024 viewBox):
a date fruit with a stem, four scan brackets and a scan line, on deep green.
Everything is drawn at 4x and downsampled for clean edges.
"""
import math
import os
from PIL import Image, ImageDraw

S = 4  # supersample factor
VB = 1024  # viewBox
GREEN = (14, 53, 39, 255)  # #0E3527
DATE_TOP = (240, 178, 74)  # #F0B24A
DATE_BOT = (169, 97, 26)  # #A9611A
STEM = (185, 138, 62)  # #B98A3E
BRACKET = (220, 235, 226)  # #DCEBE2
SCAN = (185, 240, 206)  # #B9F0CE
HILITE = (251, 215, 154)  # #FBD79A

OUT = '/downloads/nakheel/android/app/src/main/res'
SAFE_ART_WIDTH = 0.36  # of the 108dp canvas
DENSITIES = [('mdpi', 1.0), ('hdpi', 1.5), ('xhdpi', 2.0), ('xxhdpi', 3.0), ('xxxhdpi', 4.0)]


def bez(p0, p1, p2, p3, t):
    mt = 1 - t
    x = mt**3 * p0[0] + 3 * mt**2 * t * p1[0] + 3 * mt * t**2 * p2[0] + t**3 * p3[0]
    y = mt**3 * p0[1] + 3 * mt**2 * t * p1[1] + 3 * mt * t**2 * p2[1] + t**3 * p3[1]
    return x, y


def stroke_path(draw, pts, width, color):
    """Polyline with round caps/joins, drawn as thick segments + discs."""
    for a, b in zip(pts, pts[1:]):
        draw.line([a, b], fill=color, width=int(round(width)))
    r = width / 2.0
    for p in pts:
        draw.ellipse([p[0] - r, p[1] - r, p[0] + r, p[1] + r], fill=color)


def mark(size_px, mono=False):
    """Render the mark on a transparent square canvas of size_px (viewBox scaled)."""
    k = size_px / VB
    img = Image.new('RGBA', (size_px, size_px), (0, 0, 0, 0))

    def T(x, y):
        # outer group: scale 0.92 about the canvas centre
        x = (x - 512) * 0.92 + 512
        y = (y - 512) * 0.92 + 512
        return x * k, y * k

    def sc(v):
        return v * 0.92 * k

    # --- date fruit body (gradient ellipse) ---
    cx, cy = T(512, 520)
    rx, ry = sc(212), sc(252)
    body = Image.new('RGBA', (size_px, size_px), (0, 0, 0, 0))
    grad = Image.new('RGBA', (max(1, int(2 * ry)), max(1, int(2 * rx))))
    gd = ImageDraw.Draw(grad)
    h = grad.size[1]
    for yy in range(h):
        t = yy / max(1, h - 1)
        col = tuple(int(DATE_TOP[i] + (DATE_BOT[i] - DATE_TOP[i]) * t) for i in range(3))
        gd.line([(0, yy), (grad.size[0], yy)], fill=col + (255,))
    mask = Image.new('L', (size_px, size_px), 0)
    ImageDraw.Draw(mask).ellipse([cx - rx, cy - ry, cx + rx, cy + ry], fill=255)
    body.paste(grad.resize((max(1, int(2 * rx)), max(1, int(2 * ry)))), (int(cx - rx), int(cy - ry)))
    body.putalpha(mask)
    img = Image.alpha_composite(img, body)

    # --- stem ---
    layer = Image.new('RGBA', (size_px, size_px), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    p0 = T(512, 268)
    p1 = T(506, 220)
    p2 = T(520, 190)
    p3 = T(538, 168)
    pts = [bez(p0, p1, p2, p3, i / 24.0) for i in range(25)]
    stroke_path(d, pts, sc(26), (255, 255, 255, 255) if mono else STEM + (255,))
    img = Image.alpha_composite(img, layer)

    # --- highlight (skipped in monochrome) ---
    if not mono:
        hl = Image.new('RGBA', (size_px, size_px), (0, 0, 0, 0))
        hd = ImageDraw.Draw(hl)
        hrx, hry = sc(52), sc(74)
        hx, hy = T(440, 424)
        hd.ellipse([-hrx, -hry, hrx, hry], fill=HILITE + (89,))  # 0.35 alpha
        hl = hl.rotate(-18, resample=Image.BICUBIC, center=(0, 0))
        shifted = Image.new('RGBA', (size_px, size_px), (0, 0, 0, 0))
        shifted.paste(hl, (int(hx), int(hy)), hl)
        img = Image.alpha_composite(img, shifted)

    # --- scan brackets ---
    layer = Image.new('RGBA', (size_px, size_px), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    col = (255, 255, 255, 242) if mono else BRACKET + (242,)
    for path in (
        [(300, 250), (232, 250), (232, 318)],
        [(724, 250), (792, 250), (792, 318)],
        [(300, 790), (232, 790), (232, 722)],
        [(724, 790), (792, 790), (792, 722)],
    ):
        stroke_path(d, [T(*p) for p in path], sc(34), col)
    img = Image.alpha_composite(img, layer)

    # --- scan line ---
    layer = Image.new('RGBA', (size_px, size_px), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    x0, y0 = T(232, 500)
    x1, y1 = T(792, 520)
    col = (255, 255, 255, 230) if mono else SCAN + (230,)
    d.rounded_rectangle([x0, y0, x1, y1], radius=sc(10), fill=col)
    img = Image.alpha_composite(img, layer)

    return img


def art_on(canvas_px, art_fraction, background, rounded=None, circle=False):
    """Mark centred on a background, art occupying art_fraction of the canvas width."""
    img = Image.new('RGBA', (canvas_px, canvas_px), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    if background is not None:
        if circle:
            d.ellipse([0, 0, canvas_px - 1, canvas_px - 1], fill=background)
        elif rounded is not None:
            d.rounded_rectangle([0, 0, canvas_px - 1, canvas_px - 1], radius=int(canvas_px * rounded), fill=background)
        else:
            d.rectangle([0, 0, canvas_px, canvas_px], fill=background)
    # art bbox width in the mark canvas is 560/1024 of the canvas
    canvas_units = art_fraction * canvas_px / (560.0 / 1024.0)
    m = mark(int(round(canvas_units)))
    off = (canvas_px - m.size[0]) // 2
    img.alpha_composite(m, (max(0, off), max(0, off)))
    return img


def foreground(canvas_px, mono=False):
    img = Image.new('RGBA', (canvas_px, canvas_px), (0, 0, 0, 0))
    # safe zone: the whole mark (brackets included) has to sit inside the inner
    # 66dp circle of the 108dp adaptive canvas, so its diagonal must be <= 66dp.
    # art is 560 x 660 in the 1024 viewBox, ratio 1.179 -> diagonal 1.546 * width.
    canvas_units = SAFE_ART_WIDTH * canvas_px / (560.0 / 1024.0)
    m = mark(int(round(canvas_units)), mono=mono)
    off = (canvas_px - m.size[0]) // 2
    img.alpha_composite(m, (max(0, off), max(0, off)))
    return img


def save(img, path, size):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.resize((size, size), Image.LANCZOS).save(path, optimize=True)


for name, scale in DENSITIES:
    d = os.path.join(OUT, 'mipmap-' + name)
    fg_px = int(round(108 * scale))
    save(foreground(fg_px), os.path.join(d, 'ic_launcher_foreground.png'), fg_px)
    save(foreground(fg_px, mono=True), os.path.join(d, 'ic_launcher_monochrome.png'), fg_px)
    leg_px = int(round(48 * scale))
    save(art_on(leg_px * 4, 0.60, GREEN, rounded=0.20), os.path.join(d, 'ic_launcher.png'), leg_px)
    save(art_on(leg_px * 4, 0.60, GREEN, circle=True), os.path.join(d, 'ic_launcher_round.png'), leg_px)

# adaptive icon descriptors
os.makedirs(os.path.join(OUT, 'mipmap-anydpi-v26'), exist_ok=True)
os.makedirs(os.path.join(OUT, 'mipmap-anydpi-v33'), exist_ok=True)
v26 = '''<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background" />
    <foreground android:drawable="@mipmap/ic_launcher_foreground" />
</adaptive-icon>
'''
v33 = '''<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background" />
    <foreground android:drawable="@mipmap/ic_launcher_foreground" />
    <monochrome android:drawable="@mipmap/ic_launcher_monochrome" />
</adaptive-icon>
'''
for name in ('ic_launcher.xml', 'ic_launcher_round.xml'):
    open(os.path.join(OUT, 'mipmap-anydpi-v26', name), 'w').write(v26)
    open(os.path.join(OUT, 'mipmap-anydpi-v33', name), 'w').write(v33)

values = os.path.join(OUT, 'values')
os.makedirs(values, exist_ok=True)
open(os.path.join(values, 'colors.xml'), 'w').write(
    '<?xml version="1.0" encoding="utf-8"?>\n<resources>\n    <color name="ic_launcher_background">#0E3527</color>\n</resources>\n')

# preview sheet for visual checking
prev = Image.new('RGBA', (1000, 300), (245, 245, 245, 255))
prev.alpha_composite(art_on(192 * 4, 0.60, GREEN, rounded=0.20).resize((192, 192), Image.LANCZOS), (20, 54))
mask = Image.new('L', (192, 192), 0)
ImageDraw.Draw(mask).ellipse([0, 0, 191, 191], fill=255)
circ = art_on(192 * 4, 0.60, GREEN, circle=True).resize((192, 192), Image.LANCZOS)
prev.paste(circ, (232, 54), circ)
prev.alpha_composite(art_on(192 * 4, 0.60, GREEN, rounded=0.20).resize((108, 108), Image.LANCZOS), (444, 96))
prev.alpha_composite(art_on(192 * 4, 0.60, GREEN, rounded=0.20).resize((48, 48), Image.LANCZOS), (572, 126))
# adaptive foreground over its background, clipped to a squircle-ish mask
fg = foreground(432).resize((192, 192), Image.LANCZOS)
bg = Image.new('RGBA', (192, 192), GREEN)
bg.alpha_composite(fg)
sq = Image.new('L', (192, 192), 0)
ImageDraw.Draw(sq).rounded_rectangle([0, 0, 191, 191], radius=42, fill=255)
bg.putalpha(sq)
prev.alpha_composite(bg, (640, 54))
mono = foreground(432, mono=True).resize((192, 192), Image.LANCZOS)
mono_bg = Image.new('RGBA', (192, 192), (60, 60, 60, 255))
mono_bg.alpha_composite(mono)
prev.alpha_composite(mono_bg, (848, 54))
prev.convert('RGB').save('/tmp/icon-preview.png')
print('icons written')
