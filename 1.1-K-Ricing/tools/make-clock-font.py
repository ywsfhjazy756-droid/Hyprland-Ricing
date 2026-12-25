#!/usr/bin/env python3
"""Build "KRicing Blocks", the chunky digit font used by the lock screen clock.

Digits live on a 3x5 grid (the colon and "1" are 1 cell wide).
Developer tool: the TTF is committed. Needs fonttools.
"""
from pathlib import Path

from fontTools.fontBuilder import FontBuilder
from fontTools.pens.ttGlyphPen import TTGlyphPen

CELL = 140  # font units per grid cell
GAP = 64    # side bearing on each side of a glyph

GLYPHS = {
    "zero": ["###", "#.#", "#.#", "#.#", "###"],
    "one": ["#", "#", "#", "#", "#"],
    "two": ["###", "..#", "###", "#..", "###"],
    "three": ["###", "..#", "###", "..#", "###"],
    "four": ["#.#", "#.#", "###", "..#", "..#"],
    "five": ["###", "#..", "###", "..#", "###"],
    "six": ["###", "#..", "###", "#.#", "###"],
    "seven": ["###", "..#", "..#", "..#", "..#"],
    "eight": ["###", "#.#", "###", "#.#", "###"],
    "nine": ["###", "#.#", "###", "..#", "###"],
    "colon": [".", "#", ".", "#", "."],
    "space": ["..", "..", "..", "..", ".."],
}
CMAP = {
    **{ord(str(i)): n for i, n in enumerate(
        ["zero", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine"])},
    ord(":"): "colon",
    ord(" "): "space",
}

OUT = Path(__file__).resolve().parent.parent / "assets" / "fonts" / "KRicingBlocks.ttf"


def draw(rows):
    pen = TTGlyphPen(None)
    height = len(rows)
    for r, row in enumerate(rows):
        c = 0
        while c < len(row):  # merge horizontal runs into one rectangle
            if row[c] != "#":
                c += 1
                continue
            end = c
            while end < len(row) and row[end] == "#":
                end += 1
            x0, x1 = GAP + c * CELL, GAP + end * CELL
            y1 = (height - r) * CELL
            y0 = y1 - CELL
            pen.moveTo((x0, y0))
            pen.lineTo((x0, y1))
            pen.lineTo((x1, y1))
            pen.lineTo((x1, y0))
            pen.closePath()
            c = end
    return pen.glyph()


def main():
    order = [".notdef", *GLYPHS]
    glyphs = {".notdef": TTGlyphPen(None).glyph()}
    metrics = {".notdef": (CELL * 3 + GAP * 2, 0)}
    for name, rows in GLYPHS.items():
        glyphs[name] = draw(rows)
        metrics[name] = (len(rows[0]) * CELL + GAP * 2, GAP)

    fb = FontBuilder(1000, isTTF=True)
    fb.setupGlyphOrder(order)
    fb.setupCharacterMap(CMAP)
    fb.setupGlyf(glyphs)
    fb.setupHorizontalMetrics(metrics)
    fb.setupHorizontalHeader(ascent=780, descent=-80)
    fb.setupNameTable({"familyName": "KRicing Blocks", "styleName": "Regular"})
    fb.setupOS2(sTypoAscender=780, sTypoDescender=-80, usWinAscent=780, usWinDescent=80,
                sCapHeight=700, sxHeight=700)
    fb.setupPost()
    OUT.parent.mkdir(parents=True, exist_ok=True)
    fb.save(OUT)
    print(f"wrote {OUT}")


if __name__ == "__main__":
    main()
