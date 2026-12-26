#!/usr/bin/env python3
"""Desktop terminal widgets: momoi on the right half, fastfetch/clock/matrix
stacked in thirds on the left half.

They are ordinary kitty windows (class kricing-widget-*), so you can move,
resize and close them like any window; Hyprland places them on workspace 1
(see modules/rules.lua). Workspace switches and SUPER+SHIFT+W hide/show them
through kitty's remote control; SUPER+G (game mode) stops them entirely.

    widgets.py start [--force]   --force ignores the switch in Settings
    widgets.py stop
    widgets.py toggle            hide or show all of them at once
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
MOMOI_TEXT = "Youssef Hegazy"

# The same for every window: kitty reloads its config if they differ.
OPTIONS = [
    "allow_remote_control=socket-only",
    "font_size=9",
    "background_opacity=0.75",
    "window_padding_width=8",
    "confirm_os_window_close=0",
    "cursor_trail=0",
    "cursor_blink_interval=0",
    "enable_audio_bell=no",
]
# Per-window extras (fastfetch has the most lines, so it gets smaller text).
EXTRA = {"fetch": ["font_size=8"]}


def enabled():
    try:
        with open(f"{CONFIG}/kricing/settings.json", encoding="utf-8") as settings:
            return json.load(settings).get("widgets", True)
    except (OSError, ValueError):
        return True


def monitors():
    return json.loads(subprocess.check_output(["hyprctl", "-j", "monitors"], timeout=5))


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
        "momoi": [momoi, MOMOI_TEXT] if momoi else [f"{SCRIPTS}/momoi-dance", MOMOI_TEXT],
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
    if not shutil.which("kitty") or running():
        return
    if os.path.exists(SOCKET):
        os.remove(SOCKET)
    log = open(f"{RUNTIME}/kricing-widgets.log", "w", encoding="utf-8")
    for index, (name, command) in enumerate(commands().items()):
        arguments = [
            "kitty", "--single-instance", f"--instance-group={GROUP}",
            f"--listen-on=unix:{SOCKET}", f"--class=kricing-widget-{name}",
        ]
        for option in OPTIONS + EXTRA.get(name, []):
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


def toggle():
    if running() and os.path.exists(SOCKET):
        remote("resize-os-window", "--match", "all", "--action=toggle-visibility")
    else:
        start(force=True)


if __name__ == "__main__":
    action = sys.argv[1] if len(sys.argv) > 1 else "start"
    if action == "start":
        start(force="--force" in sys.argv)
    elif action == "stop":
        stop()
    elif action == "toggle":
        toggle()
    else:
        sys.exit("usage: widgets.py start [--force] | stop | toggle")
