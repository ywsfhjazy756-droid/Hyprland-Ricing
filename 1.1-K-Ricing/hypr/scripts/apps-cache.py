#!/usr/bin/env python3
"""Build the launcher lists (one file per rofi tab) from the installed apps.

Settings live in ~/.config/kricing/apps.json: pinned apps (order, name,
description, icon), hidden apps, and whether other icons are turned grayscale.
"""
import configparser
import fnmatch
import hashlib
import json
import os
import shlex
import shutil
import subprocess
import tempfile
from pathlib import Path
from xml.sax.saxutils import escape

HOME = Path.home()
CONFIG_HOME = Path(os.environ.get("XDG_CONFIG_HOME") or HOME / ".config")
DATA_HOME = Path(os.environ.get("XDG_DATA_HOME") or HOME / ".local/share")
CACHE_HOME = Path(os.environ.get("XDG_CACHE_HOME") or HOME / ".cache")

CONFIG = CONFIG_HOME / "kricing" / "apps.json"
OUT = CACHE_HOME / "kricing" / "apps"
ICON_CACHE = CACHE_HOME / "kricing" / "icons"
MONO_ICONS = DATA_HOME / "kricing" / "icons"

TABS = ["All", "Games", "Internet", "System", "Development", "Media"]
CATEGORIES = {
    "Games": {"Game"},
    "Internet": {"Network"},
    "System": {"System", "Settings"},
    "Development": {"Development"},
    "Media": {"AudioVideo", "Audio", "Video", "Graphics"},
}


def data_dirs():
    dirs = [DATA_HOME, DATA_HOME / "flatpak/exports/share"]
    dirs += [Path(p) for p in (os.environ.get("XDG_DATA_DIRS") or "/usr/local/share:/usr/share").split(":") if p]
    dirs.append(Path("/var/lib/flatpak/exports/share"))
    return list(dict.fromkeys(dirs))


def read_desktop(path):
    parser = configparser.RawConfigParser(
        interpolation=None, strict=False, delimiters=("=",), comment_prefixes=("#",)
    )
    parser.optionxform = str
    try:
        parser.read(path, encoding="utf-8")
        return dict(parser.items("Desktop Entry"))
    except (configparser.Error, UnicodeDecodeError, OSError):
        return None


def is_true(entry, key):
    return entry.get(key, "").strip().lower() == "true"


def installed_apps():
    """desktop-id -> (path, entry) for every app that should be listed."""
    apps = {}
    for base in data_dirs():
        root = base / "applications"
        if not root.is_dir():
            continue
        for path in sorted(root.rglob("*.desktop")):
            app_id = str(path.relative_to(root))[: -len(".desktop")].replace("/", "-")
            if app_id in apps:  # earlier directories win
                continue
            entry = read_desktop(path)
            apps[app_id] = (path, entry)
    visible = {}
    for app_id, (path, entry) in apps.items():
        if not entry or entry.get("Type", "Application") != "Application" or not entry.get("Name"):
            continue
        if is_true(entry, "NoDisplay") or is_true(entry, "Hidden"):
            continue
        only = [d for d in entry.get("OnlyShowIn", "").split(";") if d]
        never = entry.get("NotShowIn", "").split(";")
        if (only and "Hyprland" not in only) or "Hyprland" in never:
            continue
        try_exec = entry.get("TryExec")
        if try_exec and not shutil.which(try_exec):
            continue
        visible[app_id] = (path, entry)
    return visible


def strip_field_codes(command):
    for code in ("%f", "%F", "%u", "%U", "%i", "%c", "%k", "%d", "%D", "%n", "%N", "%v", "%m"):
        command = command.replace(code, "")
    return command.replace("%%", "%").strip()


def find_theme_icon(name):
    if not name:
        return None
    if os.path.isabs(name):
        return Path(name) if os.path.exists(name) else None
    themes = ["Papirus-Dark", "Papirus", "hicolor", "Adwaita", "breeze"]
    sizes = ["64x64", "48x48", "96x96", "128x128", "scalable", "256x256", "32x32"]
    bases = [d / "icons" for d in data_dirs()]
    for theme in themes:
        for base in bases:
            for size in sizes:
                for ext in (".svg", ".png"):
                    candidate = base / theme / size / "apps" / (name + ext)
                    if candidate.exists():
                        return candidate
    for ext in (".svg", ".png", ".xpm"):
        candidate = Path("/usr/share/pixmaps") / (name + ext)
        if candidate.exists():
            return candidate
    return None


def grayscale(source):
    """Return a cached black-and-white copy of an icon (needs ImageMagick)."""
    tool = shutil.which("magick") or shutil.which("convert")
    if not tool:
        return source
    digest = hashlib.sha1(str(source).encode()).hexdigest()[:10]
    target = ICON_CACHE / f"{source.stem}-{digest}.png"
    if target.exists() and target.stat().st_mtime >= source.stat().st_mtime:
        return target
    ICON_CACHE.mkdir(parents=True, exist_ok=True)
    result = subprocess.run(
        [tool, "-background", "none", str(source), "-resize", "64x64", "-colorspace", "Gray", str(target)],
        capture_output=True,
        timeout=20,
        check=False,
    )
    return target if result.returncode == 0 and target.exists() else source


def load_config():
    try:
        return json.loads(CONFIG.read_text(encoding="utf-8"))
    except (OSError, ValueError):
        return {}


def build():
    config = load_config()
    apps = installed_apps()
    hidden = config.get("hidden", [])
    use_gray = config.get("grayscale_icons", True)

    items = []  # (name, description, icon, info, meta, categories)
    used = set()

    def add(app_id, override):
        path, entry = apps[app_id]
        name = override.get("name") or entry["Name"]
        description = override.get("description") or entry.get("Comment") or entry.get("GenericName") or ""
        if len(description) > 46:
            description = description[:45].rstrip() + "…"
        categories = set(override.get("categories", []))
        if not categories:
            declared = set(entry.get("Categories", "").split(";"))
            categories = {tab for tab, wanted in CATEGORIES.items() if declared & wanted}

        icon = None
        if override.get("icon"):
            icon = MONO_ICONS / f"{override['icon']}.svg"
        if not icon or not icon.exists():
            icon = find_theme_icon(entry.get("Icon", ""))
            if icon and use_gray:
                icon = grayscale(icon)
        icon = str(icon) if icon else entry.get("Icon", "application-x-executable")

        if override.get("command"):
            info = "cmd:" + override["command"]
        elif is_true(entry, "Terminal"):
            info = "cmd:kitty -e sh -c " + shlex.quote(strip_field_codes(entry.get("Exec", "")))
        else:
            info = "desktop:" + str(path)

        words = [app_id, entry.get("Name", ""), entry.get("Name[ar]", ""), entry.get("GenericName", ""),
                 entry.get("GenericName[ar]", ""), entry.get("Keywords", "").replace(";", " ")]
        meta = " ".join(w for w in words if w)
        items.append((name, description, icon, info, meta, categories))
        used.add(app_id)

    for pin in config.get("pinned", []):
        patterns = pin.get("ids", [])
        match = next((a for p in patterns for a in apps if a not in used and fnmatch.fnmatchcase(a, p)), None)
        if match:
            add(match, pin)

    rest = [
        a for a in apps
        if a not in used and not any(fnmatch.fnmatchcase(a, pattern) for pattern in hidden)
    ]
    for app_id in sorted(rest, key=lambda a: apps[a][1]["Name"].lower()):
        add(app_id, {})
    return items


def row(item):
    name, description, icon, info, meta, _ = item
    clean = lambda s: s.replace("\x00", "").replace("\x1e", " ").replace("\x1f", " ").replace("\n", " ")
    name, description, info, meta, icon = map(clean, (name, description, info, meta, icon))
    text = f"<b>{escape(name)}</b>\n<span size='small' alpha='62%'>{escape(description)}</span>"
    return f"{text}\x00icon\x1f{icon}\x1finfo\x1f{info}\x1fmeta\x1f{meta}"


def write_atomic(path, data):
    fd, tmp = tempfile.mkstemp(dir=path.parent, prefix=".tmp-")
    with os.fdopen(fd, "w", encoding="utf-8") as handle:
        handle.write(data)
    os.replace(tmp, path)


def main():
    items = build()
    OUT.mkdir(parents=True, exist_ok=True)
    header = "\x00markup-rows\x1ftrue\n\x00no-custom\x1ftrue\n\x00delim\x1f\x1e\n"
    for tab in TABS:
        rows = [row(i) for i in items if tab == "All" or tab in i[5]]
        write_atomic(OUT / f"{tab}.rofi", header + "".join(r + "\x1e" for r in rows))
    write_atomic(OUT / "count", f"{len(items)}\n")


if __name__ == "__main__":
    main()
