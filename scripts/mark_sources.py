# /// script
# requires-python = ">=3.12"
# dependencies = ["pillow>=12.1"]
# ///
import re
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
COLORS = ROOT / "src/skogen/colors.gleam"
PHOTOS = ROOT / "source-photos"
OUT = ROOT / "docs/images"
FONT = ROOT / "scripts/fonts/MapleMono-NF-LightItalic.ttf"

AREA = 11
ZOOM = 9
LOUPE = AREA * ZOOM
RING_WIDTH = 4
RADIUS = LOUPE // 2 + RING_WIDTH
LINE_WIDTH = 4
NEIGHBORHOOD = 4
MAX_MARKS = 5
PANEL = 540
PANEL_MARGIN = 40
SWATCH = 110
SWATCH_CORNER = 14
SWATCH_BORDER = "#c8c8c8"
ROW = 170
TEXT_GAP = 24
NAME_Y = 2
HEX_Y = 32
RGB_Y = 80
HEX_SIZE = 40
LABEL_SIZE = 26
RING = "#ffffff"
INK = "#1b1f24"
MUTED = "#4a5560"


def palette_colors():
    colors, unset = {}, []
    for name, value in re.findall(r"^pub const (\w+)\s*=\s*(\S.*)$", COLORS.read_text(), re.M):
        hex_ = re.fullmatch(r'"#([0-9a-fA-F]{6})"', value)
        if name == "placeholder":
            continue
        if value == "placeholder":
            unset.append(name)
        elif not hex_:
            raise SystemExit(f"{COLORS.name}: {name} = {value} is not a \"#rrggbb\" value or placeholder.")
        else:
            rgb = tuple(int(hex_[1][i : i + 2], 16) for i in (0, 2, 4))
            twin = next((n for n, c in colors.items() if c == rgb), None)
            if twin:
                raise SystemExit(f"{COLORS.name}: {name} and {twin} have the same value {value}.")
            colors[name] = rgb
    return colors, unset


def find_pixels(photo, colors):
    wanted = {rgb: name for name, rgb in colors.items()}
    width = photo.width
    hits = {}
    for i, rgb in enumerate(photo.get_flattened_data()):
        name = wanted.get(rgb)
        if name:
            hits.setdefault(name, []).append((i % width, i // width))
    return hits


def neighborhood_distance(pixels, size, x, y, rgb):
    width, height = size
    total = 0
    for ny in range(max(0, y - NEIGHBORHOOD), min(height, y + NEIGHBORHOOD + 1)):
        for nx in range(max(0, x - NEIGHBORHOOD), min(width, x + NEIGHBORHOOD + 1)):
            total += sum((a - b) ** 2 for a, b in zip(pixels[nx, ny], rgb))
    return total


def best_pixel(photo, positions, rgb):
    pixels = photo.load()
    return min((neighborhood_distance(pixels, photo.size, x, y, rgb), (x, y)) for x, y in positions)


def loupe(photo, x, y):
    half = AREA // 2
    padded = Image.new("RGB", (photo.width + AREA, photo.height + AREA))
    padded.paste(photo, (half, half))
    crop = padded.crop((x, y, x + AREA, y + AREA))
    zoomed = crop.resize((LOUPE, LOUPE), Image.NEAREST)
    draw = ImageDraw.Draw(zoomed)
    edge = half * ZOOM
    draw.rectangle((edge - 2, edge - 2, edge + ZOOM + 1, edge + ZOOM + 1), outline=INK, width=2)
    draw.rectangle((edge - 1, edge - 1, edge + ZOOM, edge + ZOOM), outline=RING, width=1)
    mask = Image.new("L", (LOUPE, LOUPE), 0)
    ImageDraw.Draw(mask).ellipse((0, 0, LOUPE - 1, LOUPE - 1), fill=255)
    return zoomed, mask


def mark(photo, marks):
    height = max(photo.height, ROW * len(marks) + PANEL_MARGIN)
    canvas = Image.new("RGB", (photo.width + PANEL, height), "#ffffff")
    canvas.paste(photo, (0, 0))
    draw = ImageDraw.Draw(canvas)
    hex_font = ImageFont.truetype(str(FONT), HEX_SIZE)
    label_font = ImageFont.truetype(str(FONT), LABEL_SIZE)
    top = (height - ROW * len(marks)) // 2
    swatch_x = photo.width + PANEL_MARGIN
    tx = swatch_x + SWATCH + TEXT_GAP

    for row, (name, rgb, (x, y)) in enumerate(sorted(marks, key=lambda m: m[2][1])):
        cx = min(max(x, RADIUS), photo.width - RADIUS)
        cy = min(max(y, RADIUS), photo.height - RADIUS)
        sy = top + row * ROW + (ROW - SWATCH) // 2

        draw.line((cx, cy, swatch_x, sy + SWATCH // 2), fill=RING, width=LINE_WIDTH)
        draw.ellipse((cx - RADIUS, cy - RADIUS, cx + RADIUS, cy + RADIUS), fill=RING, outline=INK, width=2)
        zoomed, mask = loupe(photo, x, y)
        canvas.paste(zoomed, (cx - LOUPE // 2, cy - LOUPE // 2), mask)

        draw.rounded_rectangle(
            (swatch_x, sy, swatch_x + SWATCH, sy + SWATCH),
            radius=SWATCH_CORNER,
            fill=rgb,
            outline=SWATCH_BORDER,
            width=2,
        )
        draw.text((tx, sy + NAME_Y), name, font=label_font, fill=MUTED)
        draw.text((tx, sy + HEX_Y), "#%02X%02X%02X" % rgb, font=hex_font, fill=INK)
        draw.text((tx, sy + RGB_Y), "rgb(%d, %d, %d)" % rgb, font=label_font, fill=MUTED)

    return canvas


def candidates(photos, colors):
    found = {}
    for path, photo in photos.items():
        for name, positions in find_pixels(photo, colors).items():
            found.setdefault(name, {})[path] = best_pixel(photo, positions, colors[name])
    return found


def assign(options):
    slots = {}

    def place(name, seen):
        for path in sorted(options[name], key=lambda p: options[name][p]):
            if path in seen:
                continue
            seen.add(path)
            taken = slots.setdefault(path, [])
            if len(taken) < MAX_MARKS:
                taken.append(name)
                return True
            for other in list(taken):
                if place(other, seen):
                    taken.remove(other)
                    taken.append(name)
                    return True
        return False

    for name in sorted(options, key=lambda n: len(options[n])):
        if not place(name, set()):
            photos = ", ".join(path.name for path in options[name])
            raise SystemExit(
                f"Cannot place {name}: found in {photos}, and each of these photos already has "
                f"{MAX_MARKS} colors. Add a source photo that holds {name}, or raise MAX_MARKS."
            )
    return slots


def main():
    colors, unset = palette_colors()
    photos = {path: Image.open(path).convert("RGB") for path in sorted(PHOTOS.glob("*.png"))}
    options = candidates(photos, colors)
    slots = assign(options)
    OUT.mkdir(parents=True, exist_ok=True)
    for old in OUT.glob("*.webp"):
        old.unlink()
    for path, photo in photos.items():
        names = slots.get(path, [])
        if not names:
            print(f"{path.name}: no marks")
            continue
        marks = [(n, colors[n], options[n][path][1]) for n in names]
        out = OUT / f"{path.stem}.webp"
        mark(photo, marks).save(out, quality=90)
        print(f"{path.name}: " + ", ".join(f"{n} at {p}" for n, _, p in marks) + f" -> {out.relative_to(ROOT)}")
    missing = sorted(set(colors) - set(options))
    if missing:
        print("No source pixel: " + ", ".join(missing))
    if unset:
        print("No color yet: " + ", ".join(unset))


if __name__ == "__main__":
    main()
