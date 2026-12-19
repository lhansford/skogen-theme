import re
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
COLORS = ROOT / "src/skogen/colors.gleam"
PHOTOS = ROOT / "source-photos"

AREA = 11
ZOOM = 9
LOUPE = AREA * ZOOM
NEIGHBORHOOD = 4
RING = "#ffffff"
INK = "#1b1f24"
MAX_MARKS = 7


def load_photos():
    return {path: Image.open(path).convert("RGB") for path in sorted(PHOTOS.glob("*.png"))}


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


def find_pixels(photo, wanted):
    wanted = set(wanted)
    width = photo.width
    hits = {}
    for i, rgb in enumerate(photo.get_flattened_data()):
        if rgb in wanted:
            hits.setdefault(rgb, []).append((i % width, i // width))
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


def assign(options):
    slots = {}

    def place(name, seen):
        for path in options[name]:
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
            return None, name
    return slots, None
