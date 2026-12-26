pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// Shares the current colours and settings with Hyprland, kitty, rofi and hyprlock.
Singleton {
    id: root

    // Re-export whenever any of these change.
    readonly property string signature: JSON.stringify([
        Theme.hue, Theme.tint, Config.options.wallpaper, Config.options.blur, Config.options.animations,
        Config.options.gapsIn, Config.options.gapsOut, Config.options.rounding, Config.options.borderSize,
        Config.options.terminalOpacity, Config.options.terminal, Config.options.browser,
        Config.options.fileManager, Config.options.autostart, Config.options.lockClockStyle
    ])
    onSignatureChanged: debounce.restart()
    Component.onCompleted: debounce.restart()

    Timer {
        id: debounce
        interval: 350
        onTriggered: root.exportAll()
    }

    function hex(c: color, alpha: real): string {
        const h = v => Math.round(v * 255).toString(16).padStart(2, "0");
        return h(c.r) + h(c.g) + h(c.b) + (alpha < 0 ? "" : h(alpha));
    }
    function css(c: color): string {
        return "#" + hex(c, -1);
    }
    function rgba(c: color, alpha: real): string {
        return "rgba(" + hex(c, alpha) + ")";
    }
    function tone(saturation: real, lightness: real): color {
        return Qt.hsla(Theme.hue, saturation, lightness, 1);
    }

    function hyprValues(): var {
        const o = Config.options;
        const tinted = Theme.tint > 0;
        return {
            gaps_in: o.gapsIn,
            gaps_out: o.gapsOut,
            border_size: o.borderSize,
            rounding: o.rounding,
            blur: o.blur,
            animations: o.animations,
            active_border: rgba(tone(tinted ? 0.30 : 0, tinted ? 0.74 : 0.84), 0.93),
            inactive_border: rgba(tone(Theme.tint, 0.36), 0.40)
        };
    }

    // Only rewrite files (and poke programs) when something really changed, so
    // logging in doesn't override tweaks from hypr/modules/custom.lua.
    function update(file: var, content: string): bool {
        if (file.text() === content)
            return false;
        file.setText(content);
        return true;
    }

    function exportAll() {
        const values = hyprValues();
        if (writeHypr(values) && !Session.gameMode)
            applyLive(values);
        writeKitty();
        writeRofi();
        writeHyprlock();
        writeTheme();
    }

    // Apply to the running compositor without a full reload.
    function applyLive(v: var) {
        const lua = `hl.config({ general = { gaps_in = ${v.gaps_in}, gaps_out = ${v.gaps_out}, ` +
            `border_size = ${v.border_size}, col = { active_border = "${v.active_border}", ` +
            `inactive_border = "${v.inactive_border}" } }, decoration = { rounding = ${v.rounding}, ` +
            `blur = { enabled = ${v.blur} } }, animations = { enabled = ${v.animations} } })`;
        Quickshell.execDetached(["hyprctl", "eval", lua]);
    }

    function writeHypr(v: var): bool {
        const o = Config.options;
        const quote = s => JSON.stringify(String(s));
        const lines = Object.keys(v).map(k => `    ${k} = ${typeof v[k] === "string" ? quote(v[k]) : v[k]},`);
        lines.push(`    terminal = ${quote(o.terminal)},`);
        lines.push(`    browser = ${quote(o.browser)},`);
        lines.push(`    file_manager = ${quote(o.fileManager)},`);
        lines.push(`    autostart = { ${(o.autostart || []).map(quote).join(", ")} },`);
        return update(hyprFile, "-- Written by the K-Ricing shell; change these in Settings.\nreturn {\n" + lines.join("\n") + "\n}\n");
    }

    function writeKitty() {
        const t = Theme.tint;
        const g = (l, s) => css(tone(s === undefined ? t * 0.5 : s, l));
        const palette = [
            g(0.11), "#c49a9a", "#a8bca8", "#c6bea0", "#9eaabf", "#bba6bb", "#9cbcbc", g(0.78),
            g(0.36), "#dcb4b4", "#c4d6c4", "#ded6b8", "#b8c4d8", "#d4c0d4", "#b8d4d4", g(0.95)
        ];
        const lines = [
            `background_opacity ${Config.options.terminalOpacity.toFixed(2)}`,
            `foreground ${g(0.86)}`,
            `background ${css(tone(t, 0.085))}`,
            `selection_foreground ${g(0.09)}`,
            `selection_background ${g(0.82)}`,
            `cursor ${g(0.91)}`
        ].concat(palette.map((c, i) => `color${i} ${c}`));
        if (update(kittyFile, lines.join("\n") + "\n"))
            reloadKitty.restart();
    }

    function writeRofi() {
        update(rofiFile, `* {
    bg:            #${hex(Theme.bgSolid, 0.95)};
    surface:       #${hex(Theme.surface, 0.86)};
    surface-hi:    #${hex(Theme.surfaceActive, 0.95)};
    fg:            #${hex(Theme.text, 1)};
    fg-dim:        #${hex(Theme.textDim, 1)};
    border:        #${hex(tone(Theme.tint, 0.85), 0.09)};
    border-strong: #${hex(tone(Theme.tint, 0.85), 0.40)};
}
`);
    }

    function writeHyprlock() {
        const lines = [
            `$card = ${rgba(Theme.frost, 0.88)}`,
            `$edge_card = ${rgba(Qt.hsla(Theme.inkHue, 0.3, 0.98, 1), 0.62)}`,
            `$digits = ${rgba(Theme.ink, 1)}`,
            `$date = ${rgba(Qt.hsla(Theme.inkHue, Theme.tint > 0 ? 0.20 : 0.12, 0.42, 1), 1)}`,
            `$field = ${rgba(tone(Theme.tint, 0.08), 0.85)}`,
            `$edge_field = ${rgba(tone(Theme.tint, 0.90), 0.25)}`,
            `$accent = ${rgba(Theme.text, 1)}`
        ];
        const styles = {
            blocky: ["KRicing Blocks", 72],
            minimal: ["Inter Light", 60],
            mono: ["JetBrainsMono Nerd Font", 54]
        };
        const style = styles[Config.options.lockClockStyle] || styles.blocky;
        lines.push(`$lock_font = ${style[0]}`);
        lines.push(`$lock_size = ${style[1]}`);
        if (Config.options.wallpaper && !Config.options.wallpaper.endsWith(".gif"))
            lines.unshift(`$wallpaper = ${Config.options.wallpaper}`);
        update(lockFile, lines.join("\n") + "\n");
    }

    // Colours for Zen Browser and Vesktop (hypr/scripts/apps-theme.py).
    function writeTheme() {
        const content = JSON.stringify({
            background: css(Theme.bgSolid),
            surface: css(Theme.surface),
            raised: css(Theme.surfaceActive),
            text: css(Theme.text),
            accent: css(Theme.accent)
        }, null, 2) + "\n";
        if (update(themeFile, content))
            Quickshell.execDetached([Config.scripts + "/apps-theme.py"]);
    }

    Timer {
        id: reloadKitty
        interval: 400
        onTriggered: Quickshell.execDetached(["pkill", "-USR1", "-x", "kitty"])
    }

    FileView {
        id: hyprFile
        blockLoading: true
        printErrors: false
        path: Config.stateDir + "/hypr-settings.lua"
        atomicWrites: true
    }
    FileView {
        id: kittyFile
        blockLoading: true
        printErrors: false
        path: Config.stateDir + "/kitty-colors.conf"
        atomicWrites: true
    }
    FileView {
        id: rofiFile
        blockLoading: true
        printErrors: false
        path: Config.stateDir + "/rofi-colors.rasi"
        atomicWrites: true
    }
    FileView {
        id: themeFile
        blockLoading: true
        printErrors: false
        path: Config.stateDir + "/theme.json"
        atomicWrites: true
    }
    FileView {
        id: lockFile
        blockLoading: true
        printErrors: false
        path: Config.stateDir + "/hyprlock-theme.conf"
        atomicWrites: true
    }
}
