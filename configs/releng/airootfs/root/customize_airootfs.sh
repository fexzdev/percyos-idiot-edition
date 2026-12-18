#!/usr/bin/env bash
# PercyOS live image customization.

set -euo pipefail

# Create the live desktop user "percy" (auto-logged in to GNOME).
if ! id percy >/dev/null 2>&1; then
    useradd -m -u 1000 -c "Percy Jackson" \
        -G wheel,audio,video,optical,storage,power,network,rfkill,input,render \
        -s /bin/bash percy
fi
passwd -d percy >/dev/null

printf 'percy ALL=(ALL) NOPASSWD: ALL\n' > /etc/sudoers.d/10-percy
chmod 0440 /etc/sudoers.d/10-percy

# Apply the PercyOS GNOME wallpaper overrides.
glib-compile-schemas /usr/share/glib-2.0/schemas

# Apply the PercyOS GDM login screen wallpaper.
if command -v dconf >/dev/null 2>&1; then
    dconf update
fi

# Build and install paru from the AUR so it is preinstalled on the ISO.
if ! command -v paru >/dev/null 2>&1; then
    build_dir="$(mktemp -d)"
    git clone --depth 1 https://aur.archlinux.org/paru.git "${build_dir}/paru"
    chown -R percy:percy "${build_dir}"
    sudo -u percy bash -c "cd '${build_dir}/paru' && makepkg --noconfirm --nocheck"
    mapfile -t paru_pkgs < <(find "${build_dir}/paru" -maxdepth 1 -name 'paru-*.pkg.tar.*' ! -name 'paru-debug-*')
    pacman -U --noconfirm "${paru_pkgs[@]}"
    rm -rf "${build_dir}"
fi
