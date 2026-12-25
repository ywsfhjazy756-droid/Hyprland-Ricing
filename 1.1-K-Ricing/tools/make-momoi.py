#!/usr/bin/env python3
"""Animate assets/momoi/base.png into the dancing GIF used by `momoi-dance`.

Developer tool: the GIF is committed. Needs Pillow.
"""
from pathlib import Path

from PIL import Image

ASSETS = Path(__file__).resolve().parent.parent / "assets" / "momoi"
W, H = 112, 120      # canvas, in sprite pixels
SCALE = 4            # nearest-neighbour upscale, keeps the pixels crisp
INK, PAPER = (20, 20, 20, 255), (235, 235, 235, 255)

NOTE = [
    "...##.",
    "...#.#",
    "...#..",
    "...#..",
    "...#..",
    ".###..",
    "####..",
    ".##...",
]
NOTES = [
    "...######",
    "...######",
    "...#....#",
    "...#....#",
    "...#....#",
    ".###..###",
    "####.####",
    ".##...##.",
]


def stamp(canvas, pattern, x, y):
    """Draw a music note with a one-pixel dark outline."""
    pts = {(c, r) for r, row in enumerate(pattern) for c, ch in enumerate(row) if ch == "#"}
    for c, r in pts:
        for dx in (-1, 0, 1):
            for dy in (-1, 0, 1):
                px, py = x + c + dx, y + r + dy
                if (c + dx, r + dy) not in pts and 0 <= px < W and 0 <= py < H:
                    canvas.putpixel((px, py), INK)
    for c, r in pts:
        if 0 <= x + c < W and 0 <= y + r < H:
            canvas.putpixel((x + c, y + r), PAPER)


# (mirrored, squash, dx, dy, notes)
SEQUENCE = [
    (False, 0, 0, 0, [(NOTE, 92, 30)]),
    (False, 4, 0, 0, [(NOTE, 93, 28)]),
    (False, 0, 2, -5, [(NOTE, 94, 25), (NOTES, 6, 62)]),
    (False, 4, 0, 0, [(NOTES, 5, 59)]),
    (True, 0, 0, 0, [(NOTES, 4, 56), (NOTE, 9, 26)]),
    (True, 4, 0, 0, [(NOTE, 8, 23)]),
    (True, 0, -2, -5, [(NOTE, 7, 20), (NOTES, 96, 62)]),
    (True, 4, 0, 0, [(NOTES, 97, 59)]),
]


def main():
    base = Image.open(ASSETS / "base.png").convert("RGBA")
    frames = []
    for mirrored, squash, dx, dy, notes in SEQUENCE:
        sprite = base.transpose(Image.Transpose.FLIP_LEFT_RIGHT) if mirrored else base
        if squash:  # "squash and stretch" bounce
            sprite = sprite.resize((sprite.width + squash, sprite.height - squash), Image.Resampling.NEAREST)
        canvas = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        canvas.alpha_composite(sprite, ((W - sprite.width) // 2 + dx, H - sprite.height - 2 + dy))
        for pattern, x, y in notes:
            stamp(canvas, pattern, x, y)
        frames.append(canvas.resize((W * SCALE, H * SCALE), Image.Resampling.NEAREST))

    # GIF has 1-bit transparency: paint a key colour and share one palette.
    key = (255, 0, 255)
    levels = [8, 20, 62, 92, 140, 182, 205, 232, 235, 253]
    colours = [key] + [(v, v, v) for v in levels]
    palette = Image.new("P", (1, 1))
    flat = [channel for rgb in colours for channel in rgb]
    palette.putpalette(flat + [0] * (768 - len(flat)))

    indexed = []
    for frame in frames:
        flat_frame = Image.new("RGB", frame.size, key)
        flat_frame.paste(frame, mask=frame.getchannel("A"))
        indexed.append(flat_frame.quantize(palette=palette, dither=Image.Dither.NONE))

    out = ASSETS / "dance.gif"
    indexed[0].save(out, save_all=True, append_images=indexed[1:], duration=170, loop=0,
                    transparency=0, disposal=2, optimize=False)
    print(f"wrote {out} ({out.stat().st_size // 1024} KiB)")


if __name__ == "__main__":
    main()
