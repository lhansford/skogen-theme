from dataclasses import dataclass

# TODO: CLANKER-COMMENT: Sample comment that shows the comment colour.
PALETTE = {
    "background": "#2a2a26",
    "foreground": "#d0d0d2",
}


@dataclass
class ThemeColor:
    name: str
    hex_value: str
    opacity: float = 1.0

    def to_rgb(self) -> tuple[int, int, int]:
        h = self.hex_value.lstrip("#")
        return tuple(int(h[i : i + 2], 16) for i in (0, 2, 4))


for name, value in PALETTE.items():
    print(f"{name} = {value}", None, True)
