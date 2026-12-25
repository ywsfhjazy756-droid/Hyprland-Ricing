#!/usr/bin/env python3
"""Desktop terminal widgets on workspace 1: fastfetch, clock, matrix rain, momoisay.

They are kitty panels on the "bottom" layer, so every window sits above them.
hypr/modules/widgets.lua starts them and hides them on other workspaces.

    widgets.py start [--force]   --force ignores the switch in Settings
    widgets.py stop
"""
import json
import os
import shutil
import subprocess
import sys
import time

HOME = os.path.expanduser("~")
CONFIG = os.environ.get("XDG_CONFIG_HOME") or f"{HOME}/.config"
RUNTIME = os.environ.get("XDG_RUNTIME_DIR") or "/tmp"
SCRIPTS = os.path.dirname(os.path.realpath(__file__))
SOCKET = f"{RUNTIME}/kricing-widgets.sock"
GROUP = "kricing-widgets"  # one kitty process draws all four

# The same for every panel: kitty reloads its config if they differ.
OPTIONS = [
    "allow_remote_control=socket-only",
    "font_size=9",
    "background_opacity=0.55",
    "window_padding_width=8",
    "confirm_os_window_close=0",
    "cursor_trail=0",
    "cursor_blink_interval=0",
    "enable_audio_bell=no",
]


def enabled():
    try:
        with open(f"{CONFIG}/kricing/settings.json", encoding="utf-8") as settings:
            return json.load(settings).get("widgets", True)
    except (OSError, ValueError):
        return True


def monitors():
    return json.loads(subprocess.check_output(["hyprctl", "-j", "monitors"], timeout=5))


def screen():
    """Logical size of the focused monitor and the height the bar reserves."""
    for _ in range(30):
        found = monitors()
        monitor = next((m for m in found if m.get("focused")), found[0])
        if monitor["reserved"][1] > 0:
            break
        time.sleep(0.1)  # give the bar a moment at login
    width, height = monitor["width"], monitor["height"]
    if monitor.get("transform", 0) % 2:
        width, height = height, width
    scale = monitor.get("scale") or 1
    return round(width / scale), round(height / scale), monitor["reserved"][1]


def layout(width, height, bar):
    """(x, y, width, height) of each widget, in screen pixels."""
    top = max(bar, 34) + 10
    bottom = gap = 14
    side = round(width * 0.04)
    usable = height - top - bottom - gap
    left_w = round(width * 0.42)
    fetch_h = round(usable * 0.53)
    momoi_x = round(width * 0.53)
    momoi_h = round(usable * 0.5)
    return {
        "fetch": (side, top, left_w, fetch_h),
        "matrix": (side, top + fetch_h + gap, left_w, usable - fetch_h),
        "clock": (round(width * 0.66), top + round(height * 0.04), round(width * 0.24), round(height * 0.24)),
        "momoi": (momoi_x, height - bottom - momoi_h, width - momoi_x - side, momoi_h),
    }


def commands():
    sleep = ["sh", "-c", "exec sleep infinity"]
    prompt = r"\033[1;32m❯\033[0m"
    fetch = [
        "sh",
        "-c",
        f"printf '\\033[?25l{prompt} fastfetch\\n'; "
        f"fastfetch -c '{CONFIG}/fastfetch/widget.jsonc'; printf '{prompt} '; exec sleep infinity",
    ]
    momoi = shutil.which("momoisay")
    return {
        "fetch": fetch,
        "clock": [f"{SCRIPTS}/tty-clock.py"],
        "matrix": ["cmatrix", "-a", "-b", "-u", "9", "-C", "white"] if shutil.which("cmatrix") else sleep,
        "momoi": [momoi, "Hello Youssef"] if momoi else [f"{SCRIPTS}/momoi-dance", "Hello Youssef"],
    }


def running():
    found = subprocess.run(["pgrep", "-f", "--", f"--instance-group={GROUP}"], stdout=subprocess.DEVNULL, check=False)
    return found.returncode == 0


def remote(*arguments):
    subprocess.run(["kitten", "@", "--to", f"unix:{SOCKET}", *arguments], check=False, timeout=5,
                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def stop():
    subprocess.run(["pkill", "-f", "--", f"--instance-group={GROUP}"], check=False)
    for _ in range(20):
        if not running():
            break
        time.sleep(0.1)
    if os.path.exists(SOCKET):
        os.remove(SOCKET)


def start(force=False):
    if os.path.exists(f"{RUNTIME}/kricing-gamemode") or not (force or enabled()):
        return
    if not shutil.which("kitten") or running():
        return
    if os.path.exists(SOCKET):
        os.remove(SOCKET)
    rects = layout(*screen())
    log = open(f"{RUNTIME}/kricing-widgets.log", "w", encoding="utf-8")
    for index, (name, command) in enumerate(commands().items()):
        x, y, width, height = rects[name]
        arguments = [
            "kitten", "panel", "--single-instance", f"--instance-group={GROUP}",
            f"--listen-on=unix:{SOCKET}", "--layer=bottom", "--edge=none",
            f"--app-id=kricing-widget-{name}", f"--margin-left={x}", f"--margin-top={y}",
            f"--columns={width}px", f"--lines={height}px",
        ]
        for option in OPTIONS:
            arguments += ["-o", option]
        subprocess.Popen(arguments + command, stdin=subprocess.DEVNULL, stdout=log, stderr=log,
                         start_new_session=True)
        if index == 0:  # the others join this process, so wait for it
            for _ in range(100):
                if os.path.exists(SOCKET):
                    break
                time.sleep(0.05)
        else:
            time.sleep(0.15)
    if not any((m.get("activeWorkspace") or {}).get("id") == 1 for m in monitors()):
        time.sleep(0.3)
        remote("resize-os-window", "--match", "all", "--action=hide")


if __name__ == "__main__":
    action = sys.argv[1] if len(sys.argv) > 1 else "start"
    if action == "start":
        start(force="--force" in sys.argv)
    elif action == "stop":
        stop()
    else:
        sys.exit("usage: widgets.py start [--force] | stop")
