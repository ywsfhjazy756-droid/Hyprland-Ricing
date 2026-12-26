#!/usr/bin/env python3
"""Generate the KRicing-Black XCursor theme into assets/cursor/KRicing-Black.

Pure stdlib: rasterises simple polygons (black fill, white outline) and packs
them into XCursor files. Rerun after editing the shapes below.

Sizes shipped: 24 (the size Hyprland asks for) and 48 (HiDPI scaling).
"""
import struct
from pathlib import Path

OUT = Path(__file__).resolve().parent.parent / "assets" / "cursor" / "KRicing-Black" / "cursors"
BLACK = (0, 0, 0, 255)
WHITE = (255, 255, 255, 255)
CLEAR = (0, 0, 0, 0)


def point_in_poly(x, y, poly):
    inside = False
    j = len(poly) - 1
    for i in range(len(poly)):
        xi, yi = poly[i]
        xj, yj = poly[j]
        if (yi > y) != (yj > y) and x < (xj - xi) * (y - yi) / (yj - yi) + xi:
            inside = not inside
        j = i
    return inside


def raster(size, polys, width=1.0):
    """Black inside the polygons, a white outline just outside (and inside)."""
    def inside(px, py):
        x, y = (px + 0.5) / size, (py + 0.5) / size
        return any(point_in_poly(x, y, [(qx * width if False else qx, qy) for qx, qy in p]) for p in polys)

    inner = [[inside(px, py) for px in range(size)] for py in range(size)]
    step = 2 if size >= 36 else 1
    pixels = []
    for py in range(size):
        for px in range(size):
            near = any(inner[min(size - 1, max(0, py + dy))][min(size - 1, max(0, px + dx))]
                       for dy in range(-step, step + 1) for dx in range(-step, step + 1))
            if inner[py][px]:
                pixels.append(WHITE if not near and False else BLACK)
                # 1px white edge on the inside too, so the tip stays readable
                edge = any(not inner[min(size - 1, max(0, py + dy))][min(size - 1, max(0, px + dx))]
                           for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)))
                if edge:
                    pixels[-1] = WHITE
            elif near:
                pixels.append(WHITE)
            else:
                pixels.append(CLEAR)
    return pixels


def rect(x0, y0, x1, y1):
    return [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]


ARROW = [[(0.10, 0.04), (0.58, 0.38), (0.38, 0.40), (0.46, 0.62),
          (0.35, 0.66), (0.28, 0.44), (0.12, 0.56), (0.10, 0.04)]]
HAND = [rect(0.36, 0.04, 0.48, 0.42), rect(0.32, 0.30, 0.52, 0.44),
        [(0.30, 0.40), (0.62, 0.40), (0.68, 0.58), (0.62, 0.90), (0.36, 0.90), (0.28, 0.62)],
        [(0.30, 0.52), (0.14, 0.62), (0.20, 0.76), (0.34, 0.70)]]
IBEAM = [rect(0.18, 0.08, 0.82, 0.20), rect(0.42, 0.20, 0.58, 0.80), rect(0.18, 0.80, 0.82, 0.92)]
CROSSHAIR = [rect(0.44, 0.04, 0.56, 0.34), rect(0.44, 0.66, 0.56, 0.96),
             rect(0.04, 0.44, 0.34, 0.56), rect(0.66, 0.44, 0.96, 0.56)]
MOVE = [rect(0.40, 0.40, 0.60, 0.60),
        [(0.50, 0.04), (0.66, 0.28), (0.34, 0.28)],
        [(0.50, 0.96), (0.34, 0.72), (0.66, 0.72)],
        [(0.04, 0.50), (0.28, 0.34), (0.28, 0.66)],
        [(0.96, 0.50), (0.72, 0.66), (0.72, 0.34)]]


def double_arrow(horizontal):
    if horizontal:
        return [[(0.04, 0.50), (0.30, 0.28), (0.30, 0.42), (0.70, 0.42),
                 (0.70, 0.58), (0.30, 0.58), (0.30, 0.72)]]
    return [[(0.50, 0.04), (0.28, 0.30), (0.42, 0.30), (0.42, 0.70),
             (0.58, 0.70), (0.58, 0.30), (0.72, 0.30)]]


def diag_arrow(main):
    # NE-SW (nesw) or NW-SE (nwse): a thin double headed diagonal
    if main:  # NW-SE
        return [[(0.08, 0.16), (0.24, 0.08), (0.34, 0.30), (0.70, 0.66),
                 (0.92, 0.76), (0.84, 0.92), (0.64, 0.70), (0.30, 0.34), (0.16, 0.24)]]
    return [[(0.76, 0.08), (0.92, 0.16), (0.70, 0.34), (0.34, 0.70),
             (0.28, 0.92), (0.12, 0.84), (0.30, 0.66), (0.66, 0.30), (0.84, 0.16)]]


def circle_pixels(size, ring=True):
    pixels = []
    c = (size - 1) / 2
    for py in range(size):
        for px in range(size):
            d = ((px - c) ** 2 + (py - c) ** 2) ** 0.5 / c
            on_ring = 0.78 < d < 1.0
            hand = (abs(px - c) <= size * 0.045 and (c - size * 0.42) < px * 0 + py < c + 1) and py < c
            pixels.append(BLACK if on_ring or hand else (WHITE if 0.70 < d <= 0.78 or 1.0 < d <= 1.12 else CLEAR))
    return pixels


# name -> (polys or "circle", hotspot as fractions of the size)
SHAPES = {
    "default": (ARROW, (0.10, 0.04)),
    "pointer": (HAND, (0.40, 0.06)),
    "text": (IBEAM, (0.50, 0.16)),
    "vertical-text": (IBEAM, (0.50, 0.16)),
    "crosshair": (CROSSHAIR, (0.50, 0.50)),
    "move": (MOVE, (0.50, 0.50)),
    "ew-resize": (double_arrow(True), (0.50, 0.50)),
    "col-resize": (double_arrow(True), (0.50, 0.50)),
    "ns-resize": (double_arrow(False), (0.50, 0.50)),
    "row-resize": (double_arrow(False), (0.50, 0.50)),
    "nesw-resize": (diag_arrow(False), (0.50, 0.50)),
    "nwse-resize": (diag_arrow(True), (0.50, 0.50)),
    "not-allowed": ("circle", (0.50, 0.50)),
    "wait": ("circle", (0.50, 0.50)),
    "progress": ("circle", (0.50, 0.50)),
}
ALIASES = {
    "help": "default", "context-menu": "default", "alias": "pointer", "copy": "pointer",
    "cell": "text", "none": "default", "zoom-in": "pointer", "zoom-out": "pointer",
    "grab": "pointer", "grabbing": "move", "all-scroll": "move",
    "e-resize": "ew-resize", "w-resize": "ew-resize", "n-resize": "ns-resize", "s-resize": "ns-resize",
    "ne-resize": "nesw-resize", "sw-resize": "nesw-resize", "nw-resize": "nwse-resize", "se-resize": "nwse-resize",
    "top_side": "ns-resize", "bottom_side": "ns-resize", "left_side": "ew-resize", "right_side": "ew-resize",
    "top_left_corner": "nwse-resize", "bottom_right_corner": "nwse-resize",
    "top_right_corner": "nesw-resize", "bottom_left_corner": "nesw-resize",
    "left_ptr": "default", "right_ptr": "default", "hand1": "pointer", "hand2": "pointer",
    "xterm": "text", "watch": "wait", "cross": "crosshair", "fleur": "move",
}

IMAGE_TYPE = 0xFFFE0001


def pack_cursor(images):
    """images: list of (size, hotspot_x, hotspot_y, pixels). XCursor binary."""
    header_size = 16
    toc_size = 12 * len(images)
    chunks = []
    tocs = []
    offset = header_size + toc_size
    for size, hx, hy, pixels in images:
        body = struct.pack("<9I", 36, IMAGE_TYPE, size, 1, size, size, hx, hy, 0)
        body += b"".join(struct.pack("<I", (a << 24) | (r << 16) | (g << 8) | b) for r, g, b, a in pixels)
        tocs.append(struct.pack("<III", IMAGE_TYPE, size, offset))
        chunks.append(body)
        offset += len(body)
    return struct.pack("<IIII", 0x72756358, header_size, 0x00010000, len(images)) + b"".join(tocs) + b"".join(chunks)


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    written = {}
    for name, (shape, (fx, fy)) in SHAPES.items():
        images = []
        for size in (24, 48):
            pixels = circle_pixels(size) if shape == "circle" else raster(size, shape)
            images.append((size, round(fx * size), round(fy * size), pixels))
        data = pack_cursor(images)
        (OUT / name).write_bytes(data)
        written[name] = data
    for alias, target in ALIASES.items():
        (OUT / alias).write_bytes(written[target])
    print(f"wrote {len(written) + len(ALIASES)} cursors to {OUT}")


if __name__ == "__main__":
    main()
