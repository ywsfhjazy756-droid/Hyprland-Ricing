#!/usr/bin/env bash
# K-Ricing 1.1 installer for CachyOS / Arch.
#
#   ./install.sh               install packages and configs (old configs are backed up)
#   ./install.sh --no-packages only the configs
#   ./install.sh --link        symlink to this folder instead of copying (git pull updates)
#   ./install.sh --yes         don't ask questions
set -euo pipefail

ROOT=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
CONFIG=${XDG_CONFIG_HOME:-$HOME/.config}
DATA=${XDG_DATA_HOME:-$HOME/.local/share}
STATE=${XDG_STATE_HOME:-$HOME/.local/state}/kricing
BACKUP=$HOME/.config-backup/kricing-$(date +%Y%m%d-%H%M%S)-$$

PACKAGES=(
    hyprland hyprlock hypridle hyprsunset hyprpolkitagent
    xdg-desktop-portal-hyprland xdg-desktop-portal-gtk qt6-wayland qt6-svg
    quickshell rofi kitty yazi fastfetch cmatrix btop thunar
    cliphist wl-clipboard grim slurp brightnessctl playerctl libnotify
    networkmanager bluez bluez-utils pipewire pipewire-pulse wireplumber
    upower power-profiles-daemon pacman-contrib pciutils glib2
    python imagemagick papirus-icon-theme libxcursor ncurses
    ttf-jetbrains-mono-nerd inter-font noto-fonts noto-fonts-emoji
)

install_packages=1
link=0
assume_yes=0
for arg in "$@"; do
    case $arg in
        --no-packages) install_packages=0 ;;
        --link) link=1 ;;
        --yes | -y) assume_yes=1 ;;
        --help | -h) sed -n '2,8p' "$0"; exit 0 ;;
        *) echo "unknown option: $arg" >&2; exit 1 ;;
    esac
done

say() { printf '\n\e[1m==> %s\e[0m\n' "$*"; }
warn() { printf '\e[33m!!  %s\e[0m\n' "$*"; }
ask() {
    ((assume_yes)) && return 0
    local reply
    read -rp "$1 [Y/n] " reply
    [[ -z $reply || $reply == [yY]* ]]
}

[[ $EUID -ne 0 ]] || { echo "Run as your normal user, not root." >&2; exit 1; }

# ── Packages ────────────────────────────────────────────────────────────────
if ((install_packages)); then
    command -v pacman >/dev/null || { echo "pacman not found: this installer is for Arch/CachyOS." >&2; exit 1; }

    if pacman -Qq noctalia-qs &>/dev/null; then
        warn "noctalia-qs (a Quickshell fork) is installed and conflicts with quickshell."
        if ask "Remove noctalia-qs?"; then
            sudo pacman -Rns noctalia-qs || warn "Something still needs it, so it stays and K-Ricing will use it."
        fi
    fi

    repo=() aur=()
    for pkg in "${PACKAGES[@]}"; do
        # -T also accepts anything that provides it (quickshell-git, tuned-ppd...)
        pacman -T "$pkg" &>/dev/null && continue
        # TLP conflicts with power-profiles-daemon: keep the one they chose
        [[ $pkg == power-profiles-daemon ]] && pacman -Qq tlp &>/dev/null && continue
        if pacman -Si "$pkg" &>/dev/null; then repo+=("$pkg"); else aur+=("$pkg"); fi
    done

    if ((${#repo[@]})); then
        say "Installing from the repositories: ${repo[*]}"
        sudo pacman -S --needed "${repo[@]}"
    fi
    if ((${#aur[@]})); then
        helper=$(command -v paru || command -v yay || true)
        if [[ -n $helper ]]; then
            say "Installing from the AUR: ${aur[*]}"
            # One bad AUR name must never abort the whole install
            "$helper" -S --needed "${aur[@]}" ||
                warn "AUR install failed for: ${aur[*]} — continuing without it."
        else
            warn "Not in the repositories, install them yourself: ${aur[*]}"
        fi
    fi
fi

# The config is Lua (Hyprland 0.55 added it); it was checked against 0.57.
if command -v pacman >/dev/null; then
    version=$(pacman -Q hyprland 2>/dev/null || pacman -Q hyprland-git 2>/dev/null || true)
    version=${version##* }
    if [[ -n $version ]] && (($(vercmp "$version" 0.57) < 0)); then
        warn "Hyprland $version is too old for this config: update with 'sudo pacman -Syu'."
    fi
fi

# ── Files ───────────────────────────────────────────────────────────────────
backup() {
    local target=$1
    [[ -e $target || -L $target ]] || return 0
    local keep=$BACKUP/${target#"$HOME"/}
    mkdir -p "$(dirname "$keep")"
    mv "$target" "$keep"
}

# place SOURCE DESTINATION: copy (or symlink) after backing up what was there
place() {
    backup "$2"
    mkdir -p "$(dirname "$2")"
    if ((link)); then ln -s "$1" "$2"; else cp -a "$1" "$2"; fi
}

say "Installing configs (old ones go to $BACKUP)"
chmod +x "$ROOT"/hypr/scripts/*
old_custom=$CONFIG/hypr/modules/custom.lua
saved_custom=""
[[ -f $old_custom ]] && saved_custom=$(cat "$old_custom")

place "$ROOT/hypr" "$CONFIG/hypr"
place "$ROOT/quickshell" "$CONFIG/quickshell/kricing"
place "$ROOT/rofi" "$CONFIG/rofi/kricing"
place "$ROOT/kitty" "$CONFIG/kitty"
place "$ROOT/yazi" "$CONFIG/yazi"
place "$ROOT/fastfetch" "$CONFIG/fastfetch"
[[ -n $saved_custom ]] && printf '%s\n' "$saved_custom" >"$CONFIG/hypr/modules/custom.lua"

mkdir -p "$CONFIG/kricing" "$STATE" "$DATA/kricing/icons" "$DATA/icons/KRicing-Black" "$DATA/kricing/momoi" \
    "$DATA/fonts" "$DATA/applications" "$HOME/.local/bin" "$HOME/Pictures/Wallpapers"

[[ -f $CONFIG/kricing/apps.json ]] || cp "$ROOT/rofi/apps.json" "$CONFIG/kricing/apps.json"
cp "$ROOT"/assets/icons/*.svg "$DATA/kricing/icons/"
cp "$ROOT/assets/momoi/dance.gif" "$DATA/kricing/momoi/"
cp "$ROOT/assets/fonts/KRicingBlocks.ttf" "$DATA/fonts/"
# The fastfetch "K" logo is looked up under ~/.local/share/fastfetch/logos
mkdir -p "$DATA/fastfetch/logos"
cp "$ROOT/fastfetch/logos/k.txt" "$DATA/fastfetch/logos/"
# Black pointer (hypr/modules/env.lua sets XCURSOR_THEME=KRicing-Black)
cp -a "$ROOT/assets/cursor/KRicing-Black/." "$DATA/icons/KRicing-Black/"
for wallpaper in "$ROOT"/assets/wallpapers/*; do
    [[ -e $HOME/Pictures/Wallpapers/${wallpaper##*/} ]] || cp "$wallpaper" "$HOME/Pictures/Wallpapers/"
done
cp "$ROOT/desktop/kricing-settings.desktop" "$DATA/applications/"
ln -sfn "$CONFIG/hypr/scripts/momoi-dance" "$HOME/.local/bin/momoi-dance"

# momoisay (the talking cat in the widgets) is not packaged: build it from source.
# The widgets fall back to momoi-dance if this fails, so it is only a warning.
if ! command -v momoisay >/dev/null; then
    mtmp=$(mktemp -d)
    if command -v git >/dev/null && command -v make >/dev/null && command -v cc >/dev/null &&
        git clone -q --depth 1 https://github.com/Mon4sm/momoisay.git "$mtmp/src" &&
        make -C "$mtmp/src" >/dev/null 2>&1 &&
        install -m755 "$mtmp/src/momoisay" "$HOME/.local/bin/momoisay"; then
        say "Built momoisay from source"
    else
        warn "Could not build momoisay (needs git, a C compiler and ncurses: sudo pacman -S base-devel ncurses). The widgets will use momoi-dance instead."
    fi
    rm -rf "$mtmp"
fi
command -v fc-cache >/dev/null && fc-cache -f "$DATA/fonts" >/dev/null

# Files the configs include before the shell has generated them
[[ -f $STATE/kitty-colors.conf ]] || : >"$STATE/kitty-colors.conf"
[[ -f $STATE/hyprlock-theme.conf ]] ||
    echo "\$wallpaper = $HOME/Pictures/Wallpapers/kricing-crown.jpg" >"$STATE/hyprlock-theme.conf"

# Launcher list
if command -v python3 >/dev/null; then
    python3 "$CONFIG/hypr/scripts/apps-cache.py" || warn "could not build the app list yet"
fi

# Dark GTK apps (Thunar, file dialogs) with the matching icons
if command -v gsettings >/dev/null; then
    gsettings set org.gnome.desktop.interface color-scheme prefer-dark 2>/dev/null || true
    gsettings set org.gnome.desktop.interface icon-theme Papirus-Dark 2>/dev/null || true
    gsettings set org.gnome.desktop.interface cursor-theme KRicing-Black 2>/dev/null || true
    gsettings set org.gnome.desktop.interface cursor-size 24 2>/dev/null || true
fi

# ── zsh ─────────────────────────────────────────────────────────────────────
cp "$ROOT/zsh/kricing.zsh" "$CONFIG/kricing/kricing.zsh"
line="source \"$CONFIG/kricing/kricing.zsh\""
if [[ -f $HOME/.zshrc ]] && ! grep -qF "kricing.zsh" "$HOME/.zshrc"; then
    if ask "Use the K-Ricing zsh prompt and aliases? (adds one line to ~/.zshrc)"; then
        printf '\n# K-Ricing\n%s\n' "$line" >>"$HOME/.zshrc"
    fi
fi

# ── fish ──────────────────────────────────────────────────────────────────
# CachyOS fish already greets with fastfetch (our config styles it); just add
# the same aliases as zsh. conf.d is only touched when fish is around.
if [[ -d $CONFIG/fish ]] || command -v fish >/dev/null; then
    mkdir -p "$CONFIG/fish/conf.d"
    cat >"$CONFIG/fish/conf.d/kricing.fish" <<'FISH'
alias ff fastfetch
alias cmatrix 'cmatrix -C white'
alias music-dance momoi-dance
FISH
fi

# ── Services ────────────────────────────────────────────────────────────────
if ((install_packages)) && ask "Enable NetworkManager, Bluetooth and power profiles?"; then
    services=(NetworkManager.service bluetooth.service)
    if pacman -Qq tlp &>/dev/null; then
        warn "TLP is installed, so power-profiles-daemon stays off."
    elif pacman -Qq power-profiles-daemon &>/dev/null; then
        services+=(power-profiles-daemon.service)
    fi
    for service in "${services[@]}"; do
        sudo systemctl enable --now "$service" || warn "could not enable $service"
    done
fi

for daemon in dunst mako swaync; do
    command -v "$daemon" >/dev/null &&
        warn "$daemon is installed: it may take over notifications. Remove it or stop it."
done

# ── Done ────────────────────────────────────────────────────────────────────
say "Done!"
if [[ -n ${HYPRLAND_INSTANCE_SIGNATURE:-} ]]; then
    hyprctl reload >/dev/null || true
    pkill -x qs 2>/dev/null || true
    pkill -x quickshell 2>/dev/null || true
    hyprctl dispatch 'hl.dsp.exec_cmd("qs -c kricing -d")' >/dev/null || true
    echo "Hyprland reloaded and the shell started. Log out and back in once for the rest."
else
    echo "Log out, choose Hyprland on the login screen, and press SUPER + D for apps,"
    echo "SUPER + I for settings, SUPER + / to see every shortcut."
fi
