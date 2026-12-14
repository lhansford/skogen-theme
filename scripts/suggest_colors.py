# /// script
# requires-python = ">=3.12"
# dependencies = ["pillow>=12.1"]
# ///
import argparse
import base64
import html
import io
import math
import re
from dataclasses import dataclass
from pathlib import Path
from typing import NamedTuple

from PIL import ImageDraw

from sources import INK, RING, ROOT, best_pixel, find_pixels, load_photos, loupe, palette_colors

PALETTE = ROOT / "src/skogen/palette.gleam"
OUT = ROOT / "tmp/suggestions.html"
STYLES = ROOT / "scripts/suggestions.css"

HUES = {"red": 25, "orange": 60, "yellow": 95, "green": 140, "cyan": 200, "blue": 250, "magenta": 330}
WINDOWS = (30, 45)
ANY_HUE = (180,)
NORMAL_LIGHTNESS = (0.50, 0.70)
BRIGHT_LIGHTNESS = (0.70, 0.94)
COLORFUL = (0.04, 1.0)
NEUTRAL = (0.0, 0.03)
NEUTRAL_LIGHTNESS = {
    "black": (0.0, 0.25),
    "bright_black": (0.45, 0.65),
    "white": (0.80, 0.92),
    "bright_white": (0.92, 1.0),
}
BIN = 0.025
MIN_DIFFERENCE = 0.05
ANSI_ORDER = ["black", "red", "green", "yellow", "blue", "magenta", "cyan", "white"]
CONTEXT = (640, 300)
CONTEXT_RING = 16
CONTEXT_MARGIN = 10

CODE = [
    [("comment", "// Find the heaviest catches from one lake")],
    [("keyword", "import"), ("punctuation", " { "), ("variable", "fetchCatches"), ("punctuation", " } "),
     ("keyword", "from"), ("fg", " "), ("string", '"./api"'), ("punctuation", ";")],
    [],
    [("keyword", "const"), ("fg", " "), ("constant", "MAX_RESULTS"), ("punctuation", " = "),
     ("number", "25"), ("punctuation", ";")],
    [],
    [("keyword", "export async function"), ("fg", " "), ("variable", "topCatches"), ("punctuation", "("),
     ("variable", "lake"), ("punctuation", ": "), ("primitive", "string"), ("punctuation", "): "),
     ("type_", "Promise"), ("punctuation", "<"), ("type_", "Catch"), ("punctuation", "[]> {")],
    [("fg", "  "), ("keyword", "const"), ("fg", " "), ("variable", "catches"), ("punctuation", " = "),
     ("keyword", "await"), ("fg", " "), ("variable", "fetchCatches"), ("punctuation", "("),
     ("variable", "lake"), ("punctuation", ", "), ("constant", "true"), ("punctuation", ");")],
    [("fg", "  "), ("keyword", "return"), ("fg", " "), ("variable", "catches"), ("punctuation", "."),
     ("variable", "filter"), ("punctuation", "(("), ("variable", "c"), ("punctuation", ") => "),
     ("variable", "c"), ("punctuation", "."), ("variable", "weight"), ("punctuation", " > "),
     ("number", "1.5"), ("punctuation", ");")],
    [("punctuation", "}")],
]

TERMINAL = [
    [("blue", "~/skogen"), ("fg", " "), ("green", "main"), ("fg", " $ ls -F")],
    [("bright_blue", "demo/"), ("fg", "  "), ("bright_blue", "docs/"), ("fg", "  "), ("green", "build.sh*"),
     ("fg", "  "), ("cyan", "latest@"), ("fg", "  "), ("magenta", "lake.png"), ("fg", "  README.md")],
    [("blue", "~/skogen"), ("fg", " "), ("green", "main"), ("fg", " $ git status --short")],
    [("green", "M"), ("red", "M"), ("fg", " src/skogen/palette.gleam")],
    [("red", "??"), ("fg", " tmp/")],
    [("blue", "~/skogen"), ("fg", " "), ("green", "main"), ("fg", " $ gleam test")],
    [("bright_black", "12:04:01 "), ("bright_cyan", "TRACE"), ("fg", " loading test/fixtures.gleam")],
    [("bright_black", "12:04:01 "), ("bright_magenta", "DEBUG"), ("fg", " 13 tests found")],
    [("bright_black", "12:04:02 "), ("bright_yellow", "WARN "), ("fg", " unused import "), ("yellow", "gleam/list")],
    [("bright_black", "12:04:02 "), ("bright_red", "ERROR"), ("fg", " legibility_test.gleam:42")],
    [("green", "12 passed"), ("fg", ", "), ("red", "1 failed")],
]


@dataclass(frozen=True)
class Target:
    hue: float
    lightness: tuple[float, float]
    chroma: tuple[float, float]
    windows: tuple[int, ...]


class Pixel(NamedTuple):
    total: int
    path: Path
    path_count: int


def linear(channel):
    c = channel / 255
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def oklab(rgb):
    r, g, b = (linear(c) for c in rgb)
    l = (0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b) ** (1 / 3)
    m = (0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b) ** (1 / 3)
    s = (0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b) ** (1 / 3)
    return (
        0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
        1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
        0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s,
    )


def lch(lab):
    l, a, b = lab
    return l, math.hypot(a, b), math.degrees(math.atan2(b, a)) % 360


def difference(x, y):
    return math.dist(oklab(x), oklab(y))


def contrast(x, y):
    def luminance(rgb):
        r, g, b = (linear(c) for c in rgb)
        return 0.2126 * r + 0.7152 * g + 0.0722 * b

    lx, ly = luminance(x) + 0.05, luminance(y) + 0.05
    return max(lx, ly) / min(lx, ly)


def hex_(rgb):
    return "#%02x%02x%02x" % rgb


def record(source, constructor):
    block = re.search(rf"pub const \w+ =\s*{constructor}\((.*?)\n\s*\)", source, re.S)[1]
    return {key: value.strip() for key, value in re.findall(r"(\w+):\s*([^,\n]+),", block)}


def palette_roles(colors, unset):
    source = PALETTE.read_text()
    constants = dict(re.findall(r"^pub const (\w+) = (\w+)$", source, re.M))

    def resolve(role, value):
        while value in constants:
            value = constants[value]
        if value != "placeholder" and value not in colors and value not in unset:
            raise SystemExit(f"{PALETTE.name}: {role} = {value} is not a color name from colors.gleam.")
        return value

    fg = resolve("fg", "fg")
    syntax = {role: resolve(role, value) for role, value in record(source, "Syntax").items()} | {"fg": fg}
    ansi = {slot: resolve(slot, value) for slot, value in record(source, "Ansi").items()} | {"fg": fg}
    return fg, syntax, ansi


def pixel_pool(photos):
    pool = {}
    for path, photo in photos.items():
        for count, rgb in photo.getcolors(photo.width * photo.height):
            seen = pool.get(rgb, Pixel(0, path, 0))
            if count > seen.path_count:
                seen = seen._replace(path=path, path_count=count)
            pool[rgb] = seen._replace(total=seen.total + count)
    return pool


def target(name):
    base = name.removeprefix("bright_")
    lightness = BRIGHT_LIGHTNESS if name.startswith("bright_") else NORMAL_LIGHTNESS
    if name in NEUTRAL_LIGHTNESS:
        return Target(0, NEUTRAL_LIGHTNESS[name], NEUTRAL, ANY_HUE)
    if base in HUES:
        return Target(HUES[base], lightness, COLORFUL, WINDOWS)
    return Target(0, lightness, COLORFUL, ANY_HUE)


def hue_gap(a, b):
    return abs((a - b + 180) % 360 - 180)


def suggest(goal, pool, labs, avoid, count):
    low, high = goal.lightness
    least, most = goal.chroma
    fits = []
    for rgb, pixel in pool.items():
        l, c, h = lch(labs[rgb])
        if low <= l <= high and least <= c <= most:
            fits.append((rgb, pixel.total * c if least else pixel.total, h))

    for window in goal.windows:
        bins = {}
        for rgb, weight, h in fits:
            if hue_gap(h, goal.hue) > window:
                continue
            key = tuple(round(v / BIN) for v in labs[rgb])
            score, best = bins.get(key, (0, rgb))
            if pool[rgb].total > pool[best].total:
                best = rgb
            bins[key] = (score + weight, best)
        picks = []
        for _, rgb in sorted(bins.values(), reverse=True):
            others = avoid + [labs[p] for p in picks]
            if all(math.dist(labs[rgb], other) >= MIN_DIFFERENCE for other in others):
                picks.append(rgb)
                if len(picks) == count:
                    return window, picks
    return goal.windows[-1], picks


def context(photo, x, y):
    width, height = min(CONTEXT[0], photo.width), min(CONTEXT[1], photo.height)
    left = min(max(x - width // 2, 0), photo.width - width)
    top = min(max(y - height // 2, 0), photo.height - height)
    view = photo.crop((left, top, left + width, top + height))
    zoomed, mask = loupe(photo, x, y)
    cx, cy = x - left, y - top
    lx = CONTEXT_MARGIN if cx > width // 2 else width - zoomed.width - CONTEXT_MARGIN
    ly = CONTEXT_MARGIN if cy > height // 2 else height - zoomed.height - CONTEXT_MARGIN
    draw = ImageDraw.Draw(view)
    draw.line((cx, cy, lx + zoomed.width // 2, ly + zoomed.height // 2), fill=RING, width=3)
    draw.ellipse((cx - CONTEXT_RING, cy - CONTEXT_RING, cx + CONTEXT_RING, cy + CONTEXT_RING), outline=RING, width=3)
    draw.ellipse((lx - 3, ly - 3, lx + zoomed.width + 2, ly + zoomed.height + 2), fill=RING, outline=INK, width=2)
    view.paste(zoomed, (lx, ly), mask)
    buffer = io.BytesIO()
    view.save(buffer, "WEBP", quality=85)
    return "data:image/webp;base64," + base64.b64encode(buffer.getvalue()).decode()


def swatch(name, rgb):
    return f'<div class="chip"><span style="background:{hex_(rgb)}"></span>{html.escape(name)}<code>{hex_(rgb)}</code></div>'


def spans(lines, roles, preview, name):
    out = []
    for line in lines:
        parts = []
        for role, text in line:
            rgb = preview.get(roles[role])
            style = f"color:{hex_(rgb)}" if rgb else "color:#ff00ff"
            mark = ' class="pick"' if roles[role] == name else ""
            parts.append(f'<span{mark} style="{style}">{html.escape(text)}</span>')
        out.append("".join(parts))
    return "\n".join(out)


def sample(lines, roles, preview, name, background):
    return f'<pre class="code" style="background:{hex_(background)}">{spans(lines, roles, preview, name)}</pre>'


def ansi_grid(slots, preview, name, background):
    head = "<tr><th></th>" + "".join(f"<th>{base}</th>" for base in ANSI_ORDER) + "</tr>"
    rows = [head]
    for prefix, label in (("", "normal"), ("bright_", "bright")):
        cells = []
        for base in ANSI_ORDER:
            source = slots[prefix + base]
            color = preview.get(source)
            mark = ' class="current"' if source == name else ""
            if color is None:
                cells.append('<td class="unset">unset</td>')
            else:
                cells.append(
                    f'<td{mark}><span style="color:{hex_(color)}">Aa</span>'
                    f'<b style="background:{hex_(color)}"></b></td>'
                )
        rows.append(f"<tr><th>{label}</th>" + "".join(cells) + "</tr>")
    return f'<table class="term" style="background:{hex_(background)}">' + "".join(rows) + "</table>"


def card(name, rgb, source, colors, syntax, slots):
    preview = colors | {name: rgb}
    background = preview["background"]
    nearest = min(colors, key=lambda n: difference(rgb, colors[n]))
    path, image = source
    l, c, h = lch(oklab(rgb))
    uses = [role for role, color in syntax.items() if color == name and role != "fg"]
    code = sample(CODE, syntax, preview, name, background) if uses else ""
    return f"""
<article class="card">
  <div class="big" style="background:{hex_(rgb)}"></div>
  <div class="facts">
    <h3><code>{hex_(rgb)}</code></h3>
    <p>OKLCH {l:.2f} {c:.3f} {h:.0f}°</p>
    <p>Contrast on background: <b>{contrast(rgb, background):.2f}</b></p>
    <p>Nearest: {html.escape(nearest)} (ΔE {difference(rgb, colors[nearest]):.3f})</p>
    {f"<p>Syntax roles: {html.escape(', '.join(uses))}</p>" if uses else ""}
    <pre>pub const {name} = "{hex_(rgb)}"</pre>
  </div>
  <figure class="photo"><img src="{image}" alt=""><figcaption>{html.escape(path.name)}</figcaption></figure>
  {code}
  {sample(TERMINAL, slots, preview, name, background)}
  {ansi_grid(slots, preview, name, background)}
</article>"""


def page(sections, colors):
    chips = "".join(swatch(n, rgb) for n, rgb in colors.items())
    return f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>Skogen: placeholder suggestions</title>
<style>
{STYLES.read_text()}</style>
</head>
<body>
<h1>Placeholder suggestions</h1>
<p class="note">Each candidate is an exact pixel color from a source photo, so <code>mise run sources</code> can mark it.
Text in the candidate color has a dotted underline. A code sample shows only when a syntax role uses the placeholder.</p>
<h2>Current palette</h2>
<div class="chips">{chips}</div>
{"".join(sections)}
</body>
</html>"""


def main():
    parser = argparse.ArgumentParser(description="Suggest source-photo colors for placeholder palette colors.")
    parser.add_argument("names", nargs="*", help="placeholder colors to suggest for (default: all)")
    parser.add_argument("--count", type=int, default=6, help="candidates per color")
    args = parser.parse_args()

    colors, unset = palette_colors()
    names = args.names or unset
    unknown = [n for n in names if n not in unset]
    if unknown:
        raise SystemExit(f"Not a placeholder color: {', '.join(unknown)}. Placeholders: {', '.join(unset)}.")
    if not names:
        raise SystemExit("No palette color is a placeholder.")
    _, syntax, slots = palette_roles(colors, unset)

    photos = load_photos()
    pool = pixel_pool(photos)
    labs = {rgb: oklab(rgb) for rgb in pool}
    avoid = [oklab(rgb) for rgb in colors.values()]

    results = {}
    for name in names:
        goal = target(name)
        window, picks = suggest(goal, pool, labs, avoid, args.count)
        avoid += [labs[rgb] for rgb in picks]
        results[name] = (goal, window, picks)
        print(f"{name} (hue window ±{window}°): " + ", ".join(hex_(p) for p in picks))

    by_path = {}
    for _, _, picks in results.values():
        for rgb in picks:
            by_path.setdefault(pool[rgb].path, set()).add(rgb)
    sources = {}
    for path, wanted in by_path.items():
        photo = photos[path]
        for rgb, positions in find_pixels(photo, wanted).items():
            x, y = best_pixel(photo, positions, rgb)[1]
            sources[rgb] = (path, context(photo, x, y))

    sections = []
    for name, (goal, window, picks) in results.items():
        low, high = goal.lightness
        aim = f"hue {goal.hue}° ±{window}°, " if goal.windows != ANY_HUE else ""
        cards = "".join(card(name, rgb, sources[rgb], colors, syntax, slots) for rgb in picks)
        sections.append(
            f'<section><h2>{html.escape(name)}</h2>'
            f'<p class="note">Search: {aim}OKLCH lightness {low}–{high}, chroma {goal.chroma[0]}–{goal.chroma[1]}, '
            f"ΔE ≥ {MIN_DIFFERENCE} from every palette color and from the candidates above. {len(picks)} found.</p>"
            f'<div class="cards">{cards}</div></section>'
        )

    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(page(sections, colors))
    print(f"Wrote {OUT.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
