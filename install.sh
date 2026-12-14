#!/usr/bin/env bash
# Unified Arch Linux minimal dotfiles installer (no SSH required).
#
# One-line install (with or without git installed):
#   bash <(curl -fsSL https://raw.githubusercontent.com/osiic/archlinux-minimal-dotfiles/main/install.sh)
#
# Or clone first:
#   git clone --recursive https://github.com/osiic/archlinux-minimal-dotfiles.git ~/.dotfiles && ~/.dotfiles/install.sh
#
# Options:
#   --sync-only   Skip package installation; only init submodules, backup, and run sync.sh
#   --no-aur      Skip optional AUR packages (paru-bin / microsoft-edge-stable-bin / antigravity-cli)
#   -h, --help    Show help

set -euo pipefail

REPO_URL="${DOTFILES_REPO_URL:-https://github.com/osiic/archlinux-minimal-dotfiles.git}"
DEFAULT_DOTFILES_DIR="$HOME/.dotfiles"
BACKUP_DIR="$HOME/.dotfiles_backup_$(date +%Y%m%d_%H%M%S)"
SYNC_ONLY=false
NO_AUR=false

for arg in "$@"; do
    case "$arg" in
        --sync-only) SYNC_ONLY=true ;;
        --no-aur)    NO_AUR=true ;;
        -h|--help)
            cat <<'EOF'
Usage: install.sh [OPTIONS]

Options:
  --sync-only   Skip package installation; only init submodules, backup, and stow
  --no-aur      Skip optional AUR packages (paru / microsoft-edge-stable-bin / antigravity-cli)
  -h, --help    Show this help message
EOF
            exit 0
            ;;
        *)
            echo "Unknown option: $arg" >&2
            exit 1
            ;;
    esac
done

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ok()   { printf '\033[1;32m[ok]\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[warn]\033[0m %s\n' "$*" >&2; }
err()  { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; }

run_priv() {
    if [ "$(id -u)" -eq 0 ]; then
        "$@"
    elif command -v sudo >/dev/null 2>&1; then
        sudo "$@"
    else
        err "Root/sudo privilege required for: $*"
        return 1
    fi
}

CORE_PACKAGES=(
    # Core & Stow
    git stow base-devel xdg-utils python
    # Display server & i3 minimal
    xorg-server xorg-xinit xorg-xinput mesa intel-media-driver brightnessctl
    i3-wm i3blocks i3lock dmenu clipmenu maim xclip dunst libnotify
    thunar gvfs gvfs-mtp thunar-volman tumbler bluetui pavucontrol
    # Terminal, shell, editor, monitors
    alacritty starship vim btop fastfetch tmux
    # Audio, network, bluetooth, power
    pipewire pipewire-pulse pipewire-alsa wireplumber
    networkmanager bluez bluez-utils zram-generator power-profiles-daemon
    # Fonts
    ttf-jetbrains-mono-nerd noto-fonts noto-fonts-cjk noto-fonts-emoji
)

AUR_PACKAGES=(
    microsoft-edge-stable-bin
    antigravity-cli
)

resolve_dotfiles_dir() {
    if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "${BASH_SOURCE[0]}" ]; then
        local candidate
        candidate="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
        if [ -f "$candidate/sync.sh" ]; then
            DOTFILES_DIR="$candidate"
            return 0
        fi
    fi

    if ! command -v pacman >/dev/null 2>&1; then
        err "pacman not found. This installer targets Arch Linux."
        exit 1
    fi

    if ! command -v git >/dev/null 2>&1; then
        log "Installing git to clone dotfiles..."
        run_priv pacman -S --needed --noconfirm git
    fi

    DOTFILES_DIR="$DEFAULT_DOTFILES_DIR"
    if [ ! -d "$DOTFILES_DIR/.git" ]; then
        if [ -e "$DOTFILES_DIR" ]; then
            local bkp="${DOTFILES_DIR}.backup.$(date +%Y%m%d-%H%M%S)"
            warn "Backing up existing $DOTFILES_DIR -> $bkp"
            mv "$DOTFILES_DIR" "$bkp"
        fi
        log "Cloning dotfiles (with submodules) to $DOTFILES_DIR..."
        git clone --recursive "$REPO_URL" "$DOTFILES_DIR"
    fi
}

install_core_packages() {
    if ! command -v pacman >/dev/null 2>&1; then
        err "pacman not found. This installer targets Arch Linux."
        exit 1
    fi

    log "Installing core Arch Linux packages..."
    run_priv pacman -S --needed --noconfirm "${CORE_PACKAGES[@]}"
    ok "Core packages installed."
}

ensure_paru() {
    if command -v paru >/dev/null 2>&1; then
        return 0
    fi
    if [ "$(id -u)" -eq 0 ]; then
        warn "Running as root; skipping paru AUR bootstrap."
        return 1
    fi

    log "Bootstrapping paru-bin from AUR..."
    local tmp_dir
    tmp_dir="$(mktemp -d /tmp/paru-bin.XXXXXX)"
    if git clone --depth 1 https://aur.archlinux.org/paru-bin.git "$tmp_dir/paru-bin" \
        && (cd "$tmp_dir/paru-bin" && makepkg -si --noconfirm); then
        rm -rf "$tmp_dir"
        return 0
    fi
    rm -rf "$tmp_dir"
    return 1
}

install_aur_packages() {
    if [ "$NO_AUR" = true ]; then
        return 0
    fi

    if ensure_paru; then
        log "Installing AUR packages (${AUR_PACKAGES[*]})..."
        paru -S --needed --noconfirm "${AUR_PACKAGES[@]}" || warn "Some AUR installs skipped/failed."
    else
        warn "Skipping AUR packages (${AUR_PACKAGES[*]})."
    fi
}

init_submodules() {
    if [ -e "$DOTFILES_DIR/.git" ]; then
        log "Initializing/updating Git submodules (HTTPS)..."
        git -C "$DOTFILES_DIR" submodule sync --recursive
        git -C "$DOTFILES_DIR" submodule update --init --recursive
        ok "Submodules ready."
    fi
}

backup_target_if_conflict() {
    local target="$1"
    if [ -e "$target" ] && [ ! -L "$target" ]; then
        mkdir -p "$BACKUP_DIR"
        local rel="${target#"$HOME"/}"
        local dest="$BACKUP_DIR/$rel"
        mkdir -p "$(dirname "$dest")"
        warn "Backing up existing $target -> $dest"
        mv "$target" "$dest"
    fi
}

backup_existing_configs() {
    local targets=(
        "$HOME/.bashrc"
        "$HOME/.bash_profile"
        "$HOME/.xinitrc"
        "$HOME/.vimrc"
        "$HOME/.config/starship.toml"
        "$HOME/.config/alacritty/alacritty.toml"
        "$HOME/.config/alacritty/fonts.toml"
        "$HOME/.config/alacritty/themes"
        "$HOME/.config/i3"
        "$HOME/.config/i3blocks"
        "$HOME/.config/dunst/dunstrc"
        "$HOME/.config/gtk-3.0"
        "$HOME/.config/gtk-4.0"
        "$HOME/.config/microsoft-edge-stable-flags.conf"
        "$HOME/.config/mimeapps.list"
        "$HOME/.config/btop"
        "$HOME/.config/fastfetch"
    )

    for t in "${targets[@]}"; do
        backup_target_if_conflict "$t"
    done
}

install_system_configs() {
    local touchpad_src="$DOTFILES_DIR/xorg/etc/X11/xorg.conf.d/30-touchpad.conf"
    if [ -f "$touchpad_src" ]; then
        log "Installing X11 touchpad config to /etc/X11/xorg.conf.d/30-touchpad.conf..."
        run_priv install -Dm644 "$touchpad_src" /etc/X11/xorg.conf.d/30-touchpad.conf
    fi

    local zram_src="$DOTFILES_DIR/zram/etc/systemd/zram-generator.conf"
    if [ -f "$zram_src" ] && [ ! -f /etc/systemd/zram-generator.conf ]; then
        log "Installing zram config to /etc/systemd/zram-generator.conf..."
        run_priv install -Dm644 "$zram_src" /etc/systemd/zram-generator.conf
    fi

    local asus_src="$DOTFILES_DIR/modprobe/etc/modprobe.d/asus_wmi.conf"
    if [ -d /sys/devices/platform/asus-nb-wmi ] && [ -f "$asus_src" ]; then
        if [ ! -f /etc/modprobe.d/asus_wmi.conf ] || ! cmp -s "$asus_src" /etc/modprobe.d/asus_wmi.conf; then
            log "Installing ASUS Fn-Lock config to /etc/modprobe.d/asus_wmi.conf..."
            run_priv install -Dm644 "$asus_src" /etc/modprobe.d/asus_wmi.conf
            run_priv mkinitcpio -P || warn "Run 'sudo mkinitcpio -P' manually for ASUS Fn-Lock."
        fi
    fi
}

enable_services() {
    log "Enabling core system & user services..."
    for svc in NetworkManager bluetooth power-profiles-daemon; do
        if systemctl list-unit-files "${svc}.service" >/dev/null 2>&1; then
            run_priv systemctl enable --now "${svc}.service" || true
        fi
    done

    for usvc in pipewire.socket pipewire-pulse.socket wireplumber.service; do
        systemctl --user enable --now "$usvc" >/dev/null 2>&1 || true
    done
    if command -v gsettings >/dev/null 2>&1; then
        gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark' >/dev/null 2>&1 || true
    fi
    if command -v xdg-settings >/dev/null 2>&1 && command -v microsoft-edge-stable >/dev/null 2>&1; then
        xdg-settings set default-web-browser microsoft-edge.desktop >/dev/null 2>&1 || true
    fi
    ok "Services checked."
}

main() {
    resolve_dotfiles_dir

    if [ "$SYNC_ONLY" = false ]; then
        install_core_packages
        install_aur_packages
    fi

    init_submodules
    backup_existing_configs
    mkdir -p "$HOME/.vim/undo" "$HOME/.cache/clipmenu" "$HOME/.cache/clip-images" "$HOME/Pictures/Screenshots"

    log "Syncing dotfiles via GNU Stow..."
    bash "$DOTFILES_DIR/sync.sh"

    if [ "$SYNC_ONLY" = false ]; then
        install_system_configs
        enable_services
    fi

    ok "Setup complete! Start i3 with 'startx' or reload ('source ~/.bashrc' / '\$mod+Shift+r')."
}

main "$@"
