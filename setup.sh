#!/usr/bin/env bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "==> 1. Enabling [multilib]..."
if ! grep -q "^\[multilib\]" /etc/pacman.conf; then
    sudo sed -i '/^#\[multilib\]/,/^#Include = \/etc\/pacman.d\/mirrorlist/ s/^#//' /etc/pacman.conf
fi

echo "==> 2. Installing official packages..."
sudo pacman -Syu --noconfirm --needed \
    base-devel  sddm mangowm noctalia luciole \
    kitty fish neovim cava cmake starship fastfetch \
    steam vulkan-radeon lib32-vulkan-radeon \
    ttf-jetbrains-mono-nerd

echo "==> 3. Installing yay-bin..."
if ! command -v yay &> /dev/null; then
    tmpdir=$(mktemp -d)
    git clone https://archlinux.org "$tmpdir/yay-bin"
    (cd "$tmpdir/yay-bin" && makepkg -si --noconfirm)
    rm -rf "$tmpdir"
fi

echo "==> 4. Installing AUR packages..."
yay -S --noconfirm --needed \
    fetch-git \
    zen-browser-bin \
    peaclock \
    helium-browser-bin \
    bibata-cursor-theme-bin

echo "==> 5. Restoring readable configs..."
mkdir -p "$HOME/.config/mango" "$HOME/.config/fish" "$HOME/.icons/default"
touch "$HOME/.config/mango/noctalia.conf"

cp "$SCRIPT_DIR/config/mango/config.conf" "$HOME/.config/mango/config.conf"
cp "$SCRIPT_DIR/config/fish/config.fish" "$HOME/.config/fish/config.fish"
cp "$SCRIPT_DIR/config/starship.toml" "$HOME/.config/starship.toml"

cat << 'EOF' > "$HOME/.icons/default/index.theme"
[Icon Theme]
Inherits=Bibata-Modern-Amber
EOF

echo "==> 6. Enabling SDDM & Fish shell..."
sudo systemctl enable sddm
if [ "$SHELL" != "/usr/bin/fish" ]; then
    sudo chsh -s /usr/bin/fish "$USER"
fi

echo "==> Done! Reboot into SDDM, open Steam, and install Godot Engine."
