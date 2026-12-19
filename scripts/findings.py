import re
import statistics
import subprocess
from dataclasses import dataclass, field
from itertools import combinations

from color import contrast, hex_, hue_gap, lch, least_difference, oklab
from sources import ROOT

LEGIBILITY = ROOT / "src/skogen/legibility.gleam"
HARMONY = ROOT / "src/skogen/harmony.gleam"
NEUTRAL_SLOTS = {"black", "white", "bright_black", "bright_white"}

PATTERNS = {
    "contrast": r"low contrast: .+? (#\w+) on .+? (#\w+) is [\d.]+, needs ([\d.]+) \(.*\)",
    "similar": r"similar in .+? with .+?: .+? (#\w+) and .+? (#\w+) differ by [\d.]+, needs ([\d.]+) \(.*\)",
    "lightness": r"harmony: far from median lightness: .+? (#\w+) L [\d.]+, needs within ([\d.]+) of [\d.]+",
    "chroma": r"harmony: high chroma: .+? (#\w+) C [\d.]+, limit ([\d.]+)",
    "hue": r"harmony: close hues: .+? (#\w+) [\d.]+° and .+? (#\w+) [\d.]+° differ by [\d.]+°, needs ([\d.]+)°",
    "surface": r"harmony: surface step: .+? (#\w+) L [\d.]+ to .+? (#\w+) L [\d.]+, needs a rise of ([\d.]+)",
}
ORDERED = {"contrast", "surface"}


@dataclass(frozen=True)
class Limits:
    min_hue_chroma: float
    syntax: tuple[str, ...]


@dataclass
class Finding:
    kind: str
    names: tuple[str, ...]
    limit: float
    lines: list[str] = field(default_factory=list)

    def passes(self, colors, limits):
        rgbs = [colors[n] for n in self.names]
        match self.kind:
            case "contrast":
                return contrast(*rgbs) >= self.limit
            case "similar":
                return least_difference(*rgbs) >= self.limit
            case "lightness":
                median = statistics.median(lch(oklab(colors[n]))[0] for n in limits.syntax)
                return abs(lch(oklab(rgbs[0]))[0] - median) <= self.limit
            case "chroma":
                return lch(oklab(rgbs[0]))[1] <= self.limit
            case "hue":
                (_, ca, ha), (_, cb, hb) = (lch(oklab(rgb)) for rgb in rgbs)
                return min(ca, cb) < limits.min_hue_chroma or hue_gap(ha, hb) >= self.limit
            case "surface":
                below, above = (lch(oklab(rgb))[0] for rgb in rgbs)
                return above - below >= self.limit

    def title(self):
        return self.lines[0] if self.lines else f"{self.kind}: {', '.join(self.names)}"


def gleam_float(path, name):
    return float(re.search(rf"^pub const {name} = ([\d.]+)$", path.read_text(), re.M)[1])


def build_lines():
    result = subprocess.run(["gleam", "run"], cwd=ROOT, capture_output=True, text=True)
    if result.returncode:
        raise SystemExit(f"gleam run failed:\n{result.stderr}")
    return result.stdout.splitlines()


def parse(lines, colors):
    names = {hex_(rgb): name for name, rgb in colors.items()}
    found, skipped = {}, []
    for line in lines:
        for kind, pattern in PATTERNS.items():
            match = re.fullmatch(pattern, line)
            if not match:
                continue
            *hexes, limit = match.groups()
            if any(h not in names for h in hexes):
                skipped.append(line)
                break
            members = tuple(names[h] for h in hexes)
            key = (kind, members if kind in ORDERED else tuple(sorted(members)))
            finding = found.setdefault(key, Finding(kind, members, float(limit)))
            finding.limit = max(finding.limit, float(limit))
            finding.lines.append(line)
            break
    return list(found.values()), skipped


def model(syntax, slots, bg, colors):
    syntax = {role: n for role, n in syntax.items() if role != "fg" and n in colors}
    slots = {slot: n for slot, n in slots.items() if slot != "fg" and not slot.startswith("dim_") and n in colors}
    roles = list(syntax.values())
    text = sorted(set(roles) | {n for slot, n in slots.items() if slot != "black"})
    normal = [n for slot, n in slots.items() if slot not in NEUTRAL_SLOTS and not slot.startswith("bright_")]
    bright = [n for slot, n in slots.items() if slot not in NEUTRAL_SLOTS and slot.startswith("bright_")]
    unique = sorted(set(roles))
    text_contrast = gleam_float(LEGIBILITY, "text_contrast")
    min_difference = gleam_float(LEGIBILITY, "min_difference")
    max_offset = gleam_float(HARMONY, "max_lightness_offset")
    max_chroma = gleam_float(HARMONY, "max_chroma")
    min_hue_gap = gleam_float(HARMONY, "min_hue_gap")
    limits = Limits(gleam_float(HARMONY, "min_hue_chroma"), tuple(roles))
    checks = [Finding("contrast", (n, bg), text_contrast) for n in text if n != bg]
    for group in (unique, sorted(set(normal)), sorted(set(bright))):
        checks += [Finding("similar", pair, min_difference) for pair in combinations(group, 2)]
    checks += [Finding("lightness", (n,), max_offset) for n in unique]
    checks += [Finding("chroma", (n,), max_chroma) for n in sorted(set(roles + normal + bright))]
    checks += [Finding("hue", pair, min_hue_gap) for pair in combinations(unique, 2)]
    return checks, limits
