#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STOW_PACKAGES=(niri noctalia fuzzel ghostty nvim fish fastfetch btop shell)

if [[ -f /etc/gentoo-release ]]; then
    echo "==> Installing repository tools, Stow, Git, and Unzip..."
    sudo emerge --noreplace app-eselect/eselect-repository app-admin/stow dev-vcs/git app-arch/unzip

    echo "==> Enabling GURU and steam-overlay..."
    for repo in guru steam-overlay; do
        if ! eselect repository list -i | grep -q "$repo"; then
            sudo eselect repository enable "$repo"
            sudo emaint sync -r "$repo"
        fi
    done

    echo "==> Copying Portage keywords and USE flags..."
    sudo mkdir -p /etc/portage/package.accept_keywords /etc/portage/package.use
    sudo cp "$DOTFILES_DIR/portage/custom.keywords" /etc/portage/package.accept_keywords/custom
    sudo cp "$DOTFILES_DIR/portage/desktop.use" /etc/portage/package.use/desktop

    echo "==> Emerging Niri, Noctalia, NVIDIA Wayland, Audio, Gaming & CLI stack..."
    sudo emerge --noreplace --autounmask-write \
        gui-wm/niri \
        gui-apps/noctalia-shell \
        gui-apps/fuzzel \
        gui-apps/mpvpaper \
        x11-misc/sddm \
        x11-terms/ghostty \
        app-editors/neovim \
        app-shells/fish \
        app-shells/zsh \
        sys-process/btop \
        app-misc/fastfetch \
        sys-apps/ripgrep \
        gui-apps/wl-clipboard \
        gui-apps/ydotool \
        media-video/pipewire \
        media-video/wireplumber \
        media-sound/pavucontrol \
        media-video/mpv \
        net-wireless/bluez \
        net-misc/networkmanager \
        sys-apps/xdg-desktop-portal-gtk \
        media-libs/nvidia-vaapi-driver \
        gui-wm/gamescope \
        games-util/steam-launcher \
        games-util/opentabletdriver \
        sys-fs/btrfs-progs \
        app-backup/snapper \
        media-fonts/noto \
        media-fonts/noto-cjk \
        media-fonts/noto-emoji \
        media-fonts/dejavu \
        media-fonts/liberation-fonts \
        sys-apps/flatpak || {
            echo "Portage updated unmask files. Run 'sudo dispatch-conf' and re-run ./install.sh"
            exit 1
        }

    echo "==> Installing Meslo Nerd Font (for Noctalia/terminal icons)..."
    mkdir -p ~/.local/share/fonts
    if [[ ! -f ~/.local/share/fonts/MesloLGSNerdFont-Regular.ttf ]]; then
        curl -fLo /tmp/Meslo.zip https://github.com/ryanoasis/nerd-fonts/releases/latest/download/Meslo.zip
        unzip -qo /tmp/Meslo.zip -d ~/.local/share/fonts/
        rm -f /tmp/Meslo.zip
        fc-cache -fv
    fi

    echo "==> Installing Zen Browser & Discord via Flatpak..."
    flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
    flatpak install -y flathub app.zen_browser.zen com.discordapp.Discord
fi

echo "==> Copying wallpapers and linking dotfiles with Stow..."
mkdir -p ~/.local/share/wallpapers
if [[ -d "$DOTFILES_DIR/wallpapers" ]] && [[ -n "$(ls -A "$DOTFILES_DIR/wallpapers")" ]]; then
    cp -rn "$DOTFILES_DIR/wallpapers/"* ~/.local/share/wallpapers/
fi

cd "$DOTFILES_DIR"
for pkg in "${STOW_PACKAGES[@]}"; do
    if [[ -d "$pkg" ]]; then
        stow -R -v "$pkg"
    fi
done

echo "==> Done! Remember to add your user to video,input,seat,audio groups and enable seatd/elogind, dbus, bluetooth, and sddm."
