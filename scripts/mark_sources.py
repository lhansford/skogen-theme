# /// script
# requires-python = ">=3.12"
# dependencies = ["pillow>=12.1"]
# ///
from PIL import Image, ImageDraw, ImageFont

from sources import INK, LOUPE, RING, ROOT, best_pixel, find_pixels, load_photos, loupe, palette_colors

OUT = ROOT / "docs/images"
FONT = ROOT / "scripts/fonts/MapleMono-NF-LightItalic.ttf"

RING_WIDTH = 4
RADIUS = LOUPE // 2 + RING_WIDTH
LINE_WIDTH = 4
MAX_MARKS = 7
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
MUTED = "#4a5560"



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
    names = {rgb: name for name, rgb in colors.items()}
    found = {}
    for path, photo in photos.items():
        for rgb, positions in find_pixels(photo, names).items():
            found.setdefault(names[rgb], {})[path] = best_pixel(photo, positions, rgb)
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
    photos = load_photos()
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
