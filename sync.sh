#!/usr/bin/env bash
set -euo pipefail

# Skrip untuk menyinkronkan (symlink) dotfiles dari ~/.dotfiles ke $HOME via GNU Stow.
# - PACKAGES: folder standar yang mencerminkan struktur $HOME (mis. i3/.config/i3/config -> ~/.config/i3/config)
# - Submodules: sub-repo flat di submodules/ yang di-stow ke target spesifik dengan --ignore

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if ! command -v stow >/dev/null 2>&1; then
    echo "Error: 'stow' belum terpasang. Jalankan: sudo pacman -S --needed stow" >&2
    exit 1
fi

stow_submodule() {
    local name="$1"
    local target="$2"
    local src="$DOTFILES_DIR/submodules/$name"

    if [ -d "$src" ]; then
        echo "Stowing submodule: $name -> $target"
        mkdir -p "$target"
        stow --dir="$DOTFILES_DIR/submodules" --target="$target" \
            --ignore='\.git$' --ignore='\.gitignore$' --ignore='README\.md$' --ignore='install\.sh$' --ignore='setup\.sh$' \
            --restow "$name"
    fi
}

# 1. Submodule flat (sub-repo standalone)
stow_submodule "alacritty" "$HOME/.config/alacritty"
stow_submodule "starship" "$HOME/.config"
stow_submodule "dunst" "$HOME/.config/dunst"
stow_submodule "vim" "$HOME"

# 2. Daftar Stow package standar (ditambahkan bertahap di Langkah 3-5)
PACKAGES=(
    "bash"
    "xinit"
    "i3"
    "i3blocks"
    "gtk"
    "browser"
    "btop"
    "fastfetch"
)

for pkg in "${PACKAGES[@]}"; do
    echo "Stowing package: $pkg"
    stow --dir="$DOTFILES_DIR" --target="$HOME" --restow "$pkg"
done

echo "Selesai sync dotfiles!"
