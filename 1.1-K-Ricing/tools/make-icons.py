#!/usr/bin/env python3
"""Turn Nerd Font glyphs into flat white SVG icons for the launcher.

Developer tool: the generated SVGs are committed, so users never run this.
Usage: make-icons.py JetBrainsMonoNerdFont-Regular.ttf   (needs fonttools)
"""
import sys
from pathlib import Path

from fontTools.pens.boundsPen import BoundsPen
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.ttLib import TTFont

# name -> code point (Material Design Icons / Font Logos as shipped by Nerd Fonts)
ICONS = {
    "minecraft": 0xF0373,
    "discord": 0xF066F,
    "car": 0xF07AC,
    "terminal": 0xF018D,
    "firefox": 0xF0239,
    "vscode": 0xF0A1E,
    "cachyos": 0xF385,
    "folder": 0xF024B,
    "steam": 0xF04D3,
    "spotify": 0xF04C7,
    "monitor": 0xF0A07,
    "settings": 0xF0493,
    "search": 0xF0349,
    "web": 0xF059F,
    "gamepad": 0xF0297,
    "music": 0xF075A,
}

OUT = Path(__file__).resolve().parent.parent / "assets" / "icons"


def main(font_path: str) -> None:
    font = TTFont(font_path)
    cmap = font.getBestCmap()
    glyphs = font.getGlyphSet()
    OUT.mkdir(parents=True, exist_ok=True)
    for name, code in ICONS.items():
        if code not in cmap:
            sys.exit(f"{name}: U+{code:X} is not in {font_path}")
        glyph = glyphs[cmap[code]]
        bounds = BoundsPen(glyphs)
        glyph.draw(bounds)
        x0, y0, x1, y1 = bounds.bounds
        pen = SVGPathPen(glyphs)
        glyph.draw(pen)
        size = max(x1 - x0, y1 - y0) * 1.08
        cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
        # Font coordinates point up, SVG points down: flip around the x axis.
        view = f"{cx - size / 2:.0f} {-cy - size / 2:.0f} {size:.0f} {size:.0f}"
        svg = (
            f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{view}" width="64" height="64">'
            f'<path transform="scale(1,-1)" fill="#f2f2f2" d="{pen.getCommands()}"/></svg>\n'
        )
        (OUT / f"{name}.svg").write_text(svg)
    print(f"wrote {len(ICONS)} icons to {OUT}")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    main(sys.argv[1])
