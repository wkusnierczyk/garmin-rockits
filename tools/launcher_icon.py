"""The launcher icon: the game's ship, filled white, its flame one red dot, on black.

garmin-graphics-generator draws the icons (make icons): it takes the sizes from the device
definitions, and calls render() for Lite's (and the development build's) and render_premium() for
Premium's, which is Lite's with the family's gold star, Matrix Time's (#189 there), so that the two
editions can differ only by the mark. Everything in the picture is ours (design/DESIGN.md, 15.5):
the ship is source/ShipShape.mc's hull, read from there so that the two cannot drift, filled here
where the game draws it as an outline; the dot is the game's flame colour. The picture is the
owner's pick from an SVG mock-up (G2, #114), its numbers copied, centred, with nothing else in it.

As a script, it draws what that command does not, the store covers, and checks what it does not:

  tools/launcher_icon.py cover    write store/<edition>/graphics/<App>Cover.png
  tools/launcher_icon.py check    check both editions' icons' pixels, and the covers' size, weight
                                  and pixels

The covers are the same drawings at the store's 500 x 500 (playbook, reference/graphics.md, Store
imagery): Premium's with the star, Lite's without it.
"""
import math
import re
import sys
from pathlib import Path

from PIL import Image, ImageDraw

SCALE = 8
ROOT = Path(__file__).resolve().parent.parent
SHIP = (0xFF, 0xFF, 0xFF)
# The flame's dot: the game's red, the player's kick.
FLAME = (0xFF, 0x5A, 0x4A)
# The picture, in units of a 100-unit square, from the owner's mock-up (G2, #114): the hull's radius,
# its centre, the stroke round the filled hull, and the dot's radius and its distance below the
# centre, in hull radii.
SHIP_SCALE = 24
SHIP_CENTRE = (50, 47)
EDGE = 0.8
DOT_RADIUS = 5.2
DOT_OFFSET = 1.17


def hull():
    """The ship's outline as points, the nose up, in units of the hull's radius."""
    code = (Path(__file__).resolve().parent.parent / 'source/ShipShape.mc').read_text()
    body = re.search(r'HULL as Array<Float> = \[(.*?)\]', code, re.S).group(1)
    n = [float(x) for x in re.findall(r'-?\d+\.\d+', body)]
    return list(zip(n[::2], n[1::2]))


def paint(mask, shapes):
    """Fill `shapes` into `mask` at 255, pixel by pixel: a pixel is in when its centre is, as SVG
    samples it. Each shape gives, for a row's centre y, the spans of x it covers. Done here rather
    than by ImageDraw's polygon and ellipse, which round a left edge outward and a right one inward,
    so that a symmetric picture would come out lopsided."""
    draw = ImageDraw.Draw(mask)
    for j in range(mask.height):
        for shape in shapes:
            for left, right in shape(j + 0.5):
                first, last = math.ceil(left - 0.5), math.floor(right - 0.5)
                if first <= last:
                    draw.line([(first, j), (last, j)], fill=255)


def polygon(points):
    """A polygon's spans on a row, even-odd."""
    edges = list(zip(points, points[1:] + points[:1]))

    def spans(y):
        xs = sorted(x0 + (y - y0) * (x1 - x0) / (y1 - y0)
                    for (x0, y0), (x1, y1) in edges if min(y0, y1) <= y < max(y0, y1))
        return list(zip(xs[::2], xs[1::2]))
    return spans


def disc(x, y, r):
    """A disc's span on a row."""
    def spans(row):
        d = r * r - (row - y) ** 2
        return [(x - math.sqrt(d), x + math.sqrt(d))] if d >= 0 else []
    return spans


def stroke(a, b, half):
    """A round-capped segment's span on a row: what lies within `half` of the segment, a rectangle
    along it and a disc at each end. Convex, so its spans join into one."""
    (x0, y0), (x1, y1) = a, b
    length = math.hypot(x1 - x0, y1 - y0)
    nx, ny = -(y1 - y0) / length * half, (x1 - x0) / length * half
    parts = [polygon([(x0 + nx, y0 + ny), (x1 + nx, y1 + ny), (x1 - nx, y1 - ny), (x0 - nx, y0 - ny)]),
             disc(x0, y0, half), disc(x1, y1, half)]

    def spans(y):
        ends = [end for part in parts for span in part(y) for end in span]
        return [(min(ends), max(ends))] if ends else []
    return spans


def render(size):
    """The icon at size x size pixels: the ship filled white, its flame a red dot, on black.

    The owner's pick from an SVG mock-up (G2, #114), its numbers copied: in a square of 100 units,
    the hull at SHIP_SCALE with its centre at SHIP_CENTRE, filled, with an EDGE-wide round-joined
    stroke of the same white; the dot of DOT_RADIUS on the ship's axis, DOT_OFFSET hull radii below
    the centre. Each colour is a mask SCALE times the size, averaged down with Image.reduce: each
    pixel's coverage to 1/64 (the mean of SCALE x SCALE point samples), the same bytes on every run (playbook, reference/graphics.md, Artwork
    from an SVG mock-up)."""
    big = size * SCALE
    unit = big / 100
    cx, cy = SHIP_CENTRE
    points = [((cx + a * SHIP_SCALE) * unit, (cy + b * SHIP_SCALE) * unit) for a, b in hull()]
    ship = Image.new('L', (big, big), 0)
    paint(ship, [polygon(points)] + [stroke(a, b, EDGE / 2 * unit)
                                     for a, b in zip(points, points[1:] + points[:1])])
    dot = Image.new('L', (big, big), 0)
    paint(dot, [disc(cx * unit, (cy + DOT_OFFSET * SHIP_SCALE) * unit, DOT_RADIUS * unit)])

    image = Image.new('RGB', (size, size))
    image.paste(SHIP, (0, 0, size, size), ship.reduce(SCALE))
    image.paste(FLAME, (0, 0, size, size), dot.reduce(SCALE))
    return image


# Premium's mark, as fractions of the edge: the family's star, as large as Heartrate Time's cover and
# Matrix Time's icons have it (owner, 2026-12-12, #53), so that the two editions differ only by the
# star. Its black disc sits in the top right corner, beside the centred ship: its edge rounds off the
# hull's right shoulder by a pixel or two at the cover's size, as in the owner's mock-up (#114).
GOLD = (0xFF, 0xC4, 0x2E)
STAR_RADIUS = 0.19
# From the top and right edges to the star's bounding circle.
STAR_INSET = 0.04
# The inner vertices, as a fraction of the outer radius.
STAR_INNER = 0.45
# The black disc behind the star, as a multiple of its radius.
STAR_DISC = 1.12


def star_points(cx, cy, r):
    """The star's outline: ten points from the top one clockwise, outer and inner by turns."""
    return [(cx + (r if k % 2 == 0 else r * STAR_INNER) * math.cos(-math.pi / 2 + k * math.pi / 5),
             cy + (r if k % 2 == 0 else r * STAR_INNER) * math.sin(-math.pi / 2 + k * math.pi / 5))
            for k in range(10)]


def render_premium(size):
    """Premium's icon at size x size pixels: Lite's, drawn by render(), with the star in the top
    right corner on a black disc."""
    image = render(size)
    big = size * SCALE
    r = big * STAR_RADIUS
    cx, cy = big - r - big * STAR_INSET, r + big * STAR_INSET
    d = r * STAR_DISC
    # Drawn on its own, large, as masks, so the disc and the star are averaged down exactly.
    mask = Image.new('L', (big, big), 0)
    ImageDraw.Draw(mask).ellipse((cx - d, cy - d, cx + d, cy + d), fill=255)
    star = Image.new('L', (big, big), 0)
    ImageDraw.Draw(star).polygon(star_points(cx, cy, r), fill=255)
    mask, star = mask.reduce(SCALE), star.reduce(SCALE)
    image.paste((0, 0, 0), (0, 0, size, size), mask)
    image.paste(GOLD, (0, 0, size, size), star)
    return image


# Premium's launcher icons, as make icons writes them with render_premium: premium/resources-icon-
# <size>/, mapped in premium.jungle, and the fallback.
PREMIUM_ICONS = ROOT / 'premium'
PREMIUM_FALLBACK = ROOT / 'premium/resources-base/drawables/launcher_icon.png'
# Lite's, which make icons writes with render: resources-icon-<size>/ and the fallback.
LITE_FALLBACK = ROOT / 'resources/drawables/launcher_icon.png'

# The store covers: 500 x 500, as the store's dashboard asks, and at most 300 KB.
COVERS = {
    'lite': ROOT / 'store/lite/graphics/RockitsCover.png',
    'premium': ROOT / 'store/premium/graphics/RockitsPremiumCover.png',
}
COVER_SIZE = 500
COVER_LIMIT = 300 * 1000


def cover(edition):
    """An edition's store cover: its icon at COVER_SIZE."""
    return (render_premium if edition == 'premium' else render)(COVER_SIZE)


def write_covers():
    for edition, path in COVERS.items():
        path.parent.mkdir(parents=True, exist_ok=True)
        cover(edition).save(path, optimize=True)
        print(f"  {COVER_SIZE}x{COVER_SIZE}  {path.relative_to(ROOT)}  ({path.stat().st_size} bytes)")


def read_png(path):
    """(size, RGB bytes) of the image at `path`, or None when there is none: a missing file, or a
    Git LFS pointer in a clone made without LFS."""
    try:
        with Image.open(path) as image:
            return image.size, image.convert('RGB').tobytes()
    except (OSError, ValueError):
        return None


def check():
    """What garmin-graphics-generator icons --check does not check, which is sizes, the mapping and
    the table: that both editions' icons and fallbacks, and both covers, hold what this file draws
    now (decoded pixels, not file bytes, so another platform's zlib does not matter), and the
    covers' size and weight."""
    problems = 0

    def report(ok, what):
        nonlocal problems
        print(f"  {'OK  ' if ok else 'FAIL'}  {what}")
        problems += not ok

    unreadable = ' (missing, or not a PNG: an LFS pointer? git lfs pull, or make icons)'
    lite = sorted(ROOT.glob('resources-icon-*/drawables/launcher_icon.png'))
    report(bool(lite), 'resources-icon-*/ holds icons')
    for path in lite + [LITE_FALLBACK]:
        got = read_png(path)
        ok = got is not None and got[0][0] == got[0][1] and got[1] == render(got[0][0]).tobytes()
        report(ok, f'{path.relative_to(ROOT)} is what render draws'
               + (unreadable if got is None else '; else run make icons'))
    icons = sorted(PREMIUM_ICONS.glob('resources-icon-*/drawables/launcher_icon.png'))
    report(bool(icons), 'premium/resources-icon-*/ holds icons')
    for path in icons + [PREMIUM_FALLBACK]:
        got = read_png(path)
        ok = got is not None and got[0][0] == got[0][1] and got[1] == render_premium(got[0][0]).tobytes()
        report(ok, f'{path.relative_to(ROOT)} is what render_premium draws'
               + (unreadable if got is None else '; else run make icons'))
    for edition, path in COVERS.items():
        name = path.relative_to(ROOT)
        got = read_png(path)
        if got is None:
            report(False, f'{name} is a cover{unreadable}')
            continue
        size, pixels = got
        report(size == (COVER_SIZE, COVER_SIZE), f'{name} is {COVER_SIZE}x{COVER_SIZE} ({size[0]}x{size[1]})')
        weight = path.stat().st_size
        report(weight <= COVER_LIMIT, f'{name} is at most {COVER_LIMIT // 1000} KB ({weight} bytes)')
        report(size == (COVER_SIZE, COVER_SIZE) and pixels == cover(edition).tobytes(),
               f'{name} is what the renderer draws; else run make icons')
    return 1 if problems else 0


if __name__ == '__main__':
    if sys.argv[1:] == ['cover']:
        write_covers()
    elif sys.argv[1:] == ['check']:
        sys.exit(check())
    else:
        sys.exit(__doc__)
