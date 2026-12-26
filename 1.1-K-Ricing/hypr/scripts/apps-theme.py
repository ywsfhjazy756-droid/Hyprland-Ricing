#!/usr/bin/env python3
"""Make Zen Browser and Vesktop see-through and give them the desktop's colours.

Reads ~/.local/state/kricing/theme.json (written by the shell). Runs at login and
after every theme change. Zen uses new colours on its next start; Vesktop reloads
its theme file live.

Transparency is switched on only once per profile: if you turn it off inside an
app, it stays off, and only the colours keep updating.
"""
import configparser
import json
import os
import shutil

HOME = os.path.expanduser("~")
CONFIG = os.environ.get("XDG_CONFIG_HOME") or f"{HOME}/.config"
STATE = (os.environ.get("XDG_STATE_HOME") or f"{HOME}/.local/state") + "/kricing"

# Until the shell has written its theme
FALLBACK = {
    "background": "#141414", "surface": "#1f1f1f", "raised": "#2c2c2c",
    "text": "#eeeeee", "accent": "#eeeeee",
}


def rgba(color, alpha):
    red, green, blue = (int(color[i:i + 2], 16) for i in (1, 3, 5))
    return f"rgba({red}, {green}, {blue}, {alpha})"


def read(path, default=""):
    try:
        with open(path, encoding="utf-8") as file:
            return file.read()
    except OSError:
        return default


def write(path, content):
    if read(path, None) == content:
        return
    os.makedirs(os.path.dirname(path), exist_ok=True)
    temporary = path + ".kricing-new"
    with open(temporary, "w", encoding="utf-8") as file:
        file.write(content)
    os.replace(temporary, path)


# ── Zen ─────────────────────────────────────────────────────────────────────
ZEN_PREFS = """
// K-Ricing: see-through window in the desktop colours (delete to undo)
user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);
user_pref("zen.widget.linux.transparency", true);
user_pref("zen.view.window.scheme", 2);
"""
ZEN_IMPORT = '@import "kricing.css";\n'


def zen_css(theme):
    return f"""/* Written by K-Ricing; the colours follow the wallpaper. */
:root {{
    --zen-primary-color: {theme["accent"]} !important;
}}
#zen-browser-background::before,
#zen-toolbar-background::before {{
    display: none !important;
}}
#zen-browser-background::after,
#zen-toolbar-background::after {{
    background: {rgba(theme["background"], 0.72)} !important;
    opacity: 1 !important;
}}
"""


def zen_profiles():
    for root in (f"{CONFIG}/zen", f"{HOME}/.zen", f"{HOME}/.var/app/app.zen_browser.zen/.zen"):
        profiles = configparser.ConfigParser(interpolation=None)
        try:
            profiles.read(f"{root}/profiles.ini", encoding="utf-8")
        except configparser.Error:
            continue
        for name in profiles.sections():
            path = profiles[name].get("Path")
            if not (name.startswith("Profile") and path):
                continue
            if profiles[name].get("IsRelative", "1") == "1":
                path = f"{root}/{path}"
            if os.path.isdir(path):
                yield os.path.realpath(path)


def theme_zen(theme, enabled):
    for profile in sorted(set(zen_profiles())):
        write(f"{profile}/chrome/kricing.css", zen_css(theme))
        if profile in enabled:
            continue
        chrome = read(f"{profile}/chrome/userChrome.css")
        if "kricing.css" not in chrome:
            write(f"{profile}/chrome/userChrome.css", ZEN_IMPORT + chrome)
        prefs = read(f"{profile}/user.js")
        if "K-Ricing" not in prefs:
            write(f"{profile}/user.js", prefs + ZEN_PREFS)
        enabled.append(profile)


# ── Vesktop ─────────────────────────────────────────────────────────────────
def vesktop_css(theme):
    background, surface, raised = theme["background"], theme["surface"], theme["raised"]
    return f"""/**
 * @name K-Ricing
 * @description Desktop colours in a see-through window.
 * @version 1.1
 */
html,
body,
[class*="appMount_"],
[class^="bg_"],
[class^="app_"],
[class^="layers_"],
[class^="layer_"] {{
    background: transparent !important;
}}
#app-mount {{
    background: {rgba(background, 0.72)} !important;
}}
.theme-dark,
.theme-darker,
.theme-midnight {{
    --background-base-lowest: transparent !important;
    --background-base-lower: {rgba(surface, 0.30)} !important;
    --background-base-low: {rgba(surface, 0.40)} !important;
    --chat-background-default: {rgba(surface, 0.40)} !important;
    --background-surface-high: {rgba(surface, 0.96)} !important;
    --background-surface-higher: {rgba(raised, 0.97)} !important;
    --background-surface-highest: {rgba(raised, 0.98)} !important;
    --background-primary: {rgba(surface, 0.40)} !important;
    --background-secondary: {rgba(surface, 0.30)} !important;
    --background-secondary-alt: {rgba(surface, 0.45)} !important;
    --background-tertiary: transparent !important;
    --channeltextarea-background: {rgba(raised, 0.60)} !important;
    --background-floating: {rgba(raised, 0.97)} !important;
    --modal-background: {rgba(surface, 0.97)} !important;
}}
"""


def vesktop_dirs():
    native = os.environ.get("VENCORD_USER_DATA_DIR") or f"{CONFIG}/vesktop"
    flatpak = f"{HOME}/.var/app/dev.vencord.Vesktop/config/vesktop"
    if os.path.isdir(native) or shutil.which("vesktop"):
        yield native
    if os.path.isdir(flatpak):
        yield flatpak


def theme_vesktop(theme, enabled):
    for folder in vesktop_dirs():
        write(f"{folder}/themes/kricing.theme.css", vesktop_css(theme))
        if folder in enabled:
            continue
        path = f"{folder}/settings/settings.json"
        try:
            settings = json.loads(read(path) or "{}")
        except ValueError:
            continue  # never overwrite a file we can't understand
        settings["transparent"] = True
        themes = settings.setdefault("enabledThemes", [])
        if "kricing.theme.css" not in themes:
            themes.append("kricing.theme.css")
        write(path, json.dumps(settings, indent=4) + "\n")
        enabled.append(folder)


def main():
    theme = dict(FALLBACK)
    try:
        theme.update(json.loads(read(f"{STATE}/theme.json") or "{}"))
    except ValueError:
        pass
    try:
        done = json.loads(read(f"{STATE}/apps-theme.json") or "{}")
    except ValueError:
        done = {}
    theme_zen(theme, done.setdefault("zen", []))
    theme_vesktop(theme, done.setdefault("vesktop", []))
    write(f"{STATE}/apps-theme.json", json.dumps(done, indent=2) + "\n")


if __name__ == "__main__":
    main()
