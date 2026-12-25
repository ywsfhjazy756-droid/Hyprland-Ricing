#!/usr/bin/env python3
"""A big, quiet clock for the desktop widget: HH:MM in block digits and the date."""
import datetime
import os
import sys
import time

DIGITS = {
    "0": ["###", "# #", "# #", "# #", "###"],
    "1": [" # ", "## ", " # ", " # ", "###"],
    "2": ["###", "  #", "###", "#  ", "###"],
    "3": ["###", "  #", "###", "  #", "###"],
    "4": ["# #", "# #", "###", "  #", "  #"],
    "5": ["###", "#  ", "###", "  #", "###"],
    "6": ["###", "#  ", "###", "# #", "###"],
    "7": ["###", "  #", "  #", "  #", "  #"],
    "8": ["###", "# #", "###", "# #", "###"],
    "9": ["###", "# #", "###", "  #", "###"],
    ":": [" ", "#", " ", "#", " "],
}


def big(text, pixel="██"):
    blank = " " * len(pixel)
    return [
        blank.join("".join(pixel if dot == "#" else blank for dot in DIGITS[char][row]) for char in text)
        for row in range(5)
    ]


def draw(now, columns, lines):
    date = now.strftime("%Y-%m-%d  (%a)").upper()
    block = [(line, "1") for line in big(now.strftime("%H:%M"))] + [("", "0"), (date, "2")]
    top = max(0, (lines - len(block)) // 2)
    out = ["\033[?25l\033[2J"]
    for row, (line, style) in enumerate(block[: lines - top]):
        left = max(0, (columns - len(line)) // 2)
        out.append(f"\033[{top + row + 1};{left + 1}H\033[{style}m{line[:columns]}\033[0m")
    sys.stdout.write("".join(out))
    sys.stdout.flush()


def main():
    shown = None
    while True:
        now = datetime.datetime.now()
        size = os.get_terminal_size()
        state = (now.strftime("%Y%m%d%H%M"), size)
        if state != shown:
            draw(now, size.columns, size.lines)
            shown = state
        time.sleep(1.01 - now.microsecond / 1_000_000)


if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        pass
