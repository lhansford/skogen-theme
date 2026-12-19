import math

VISIONS = {
    "typical vision": None,
    "protanopia": ((0.152286, 1.052583, -0.204868), (0.114503, 0.786281, 0.099216), (-0.003882, -0.048116, 1.051998)),
    "deuteranopia": ((0.367322, 0.860646, -0.227968), (0.280085, 0.672501, 0.047413), (-0.01182, 0.04294, 0.968881)),
    "tritanopia": ((1.255528, -0.076749, -0.178779), (-0.078411, 0.930809, 0.147602), (0.004733, 0.691367, 0.3039)),
}


def linear(channel):
    c = channel / 255
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def linear_rgb(rgb):
    return tuple(linear(c) for c in rgb)


def oklab_linear(rgb):
    r, g, b = rgb
    l = (0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b) ** (1 / 3)
    m = (0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b) ** (1 / 3)
    s = (0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b) ** (1 / 3)
    return (
        0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
        1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
        0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s,
    )


def oklab(rgb):
    return oklab_linear(linear_rgb(rgb))


def lch(lab):
    l, a, b = lab
    return l, math.hypot(a, b), math.degrees(math.atan2(b, a)) % 360


def difference(x, y):
    return math.dist(oklab(x), oklab(y))


def simulate(rgb, vision):
    rows = VISIONS[vision]
    lin = linear_rgb(rgb)
    if rows is None:
        return lin
    return tuple(min(max(sum(k * c for k, c in zip(row, lin)), 0.0), 1.0) for row in rows)


def least_difference(x, y):
    return min(math.dist(oklab_linear(simulate(x, v)), oklab_linear(simulate(y, v))) for v in VISIONS)


def contrast(x, y):
    def luminance(rgb):
        r, g, b = linear_rgb(rgb)
        return 0.2126 * r + 0.7152 * g + 0.0722 * b

    lx, ly = luminance(x) + 0.05, luminance(y) + 0.05
    return max(lx, ly) / min(lx, ly)


def hue_gap(a, b):
    return abs((a - b + 180) % 360 - 180)


def hex_(rgb):
    return "#%02x%02x%02x" % rgb
