#!/bin/bash
#===============================================================================
# PandaOS Branding Script
# Replaces Ubuntu branding with PandaOS branding
#===============================================================================

set -e

SETUP_DIR="/tmp/pandaos-setup"
ASSETS_DIR="${SETUP_DIR}/assets"

echo "[PandaOS] Applying PandaOS branding..."

#===============================================================================
# Verify assets exist
#===============================================================================
check_asset() {
    if [[ ! -f "$1" ]]; then
        echo "[ERROR] Required asset not found: $1"
        exit 1
    fi
}

check_asset "${ASSETS_DIR}/logo/pandaos-logo.png"
check_asset "${ASSETS_DIR}/boot/pandaos-boot-logo.png"
check_asset "${ASSETS_DIR}/wallpapers/pandaos-wallpaper-default.png"
check_asset "${ASSETS_DIR}/login/pandaos-login-background.png"
check_asset "${ASSETS_DIR}/installer/pandaos-installer-logo.png"

#===============================================================================
# Configure os-release
#===============================================================================
echo "[PandaOS] Configuring /etc/os-release..."

cat > /etc/os-release << 'EOF'
PRETTY_NAME="PandaOS 1.0 (Bamboo)"
NAME="PandaOS"
VERSION_ID="1.0"
VERSION="1.0 (Bamboo)"
VERSION_CODENAME=bamboo
ID=pandaos
ID_LIKE=ubuntu debian
HOME_URL="https://pandaos.org"
SUPPORT_URL="https://pandaos.org/support"
BUG_REPORT_URL="https://pandaos.org/bugs"
PRIVACY_POLICY_URL="https://pandaos.org/privacy"
UBUNTU_CODENAME=noble
EOF

# Also update lsb-release
cat > /etc/lsb-release << 'EOF'
DISTRIB_ID=PandaOS
DISTRIB_RELEASE=1.0
DISTRIB_CODENAME=bamboo
DISTRIB_DESCRIPTION="PandaOS 1.0 (Bamboo)"
EOF

#===============================================================================
# Install system logo
#===============================================================================
echo "[PandaOS] Installing system logos..."

# Create logo directories
mkdir -p /usr/share/pixmaps
mkdir -p /usr/share/icons/hicolor/256x256/apps
mkdir -p /usr/share/pandaos

# Install main logo
cp "${ASSETS_DIR}/logo/pandaos-logo.png" /usr/share/pixmaps/pandaos-logo.png
cp "${ASSETS_DIR}/logo/pandaos-logo.png" /usr/share/icons/hicolor/256x256/apps/pandaos-logo.png
cp "${ASSETS_DIR}/logo/pandaos-logo.png" /usr/share/pandaos/logo.png

# Create symbolic link for distribution logo
ln -sf /usr/share/pixmaps/pandaos-logo.png /usr/share/pixmaps/distributor-logo.png
ln -sf /usr/share/pixmaps/pandaos-logo.png /usr/share/icons/hicolor/256x256/apps/distributor-logo.png

#===============================================================================
# Install default wallpaper
#===============================================================================
echo "[PandaOS] Installing default wallpaper..."

# Create wallpaper directories
mkdir -p /usr/share/wallpapers/PandaOS/contents/images
mkdir -p /usr/share/backgrounds/pandaos

# Install wallpaper
cp "${ASSETS_DIR}/wallpapers/pandaos-wallpaper-default.png" /usr/share/wallpapers/PandaOS/contents/images/
cp "${ASSETS_DIR}/wallpapers/pandaos-wallpaper-default.png" /usr/share/backgrounds/pandaos/default.png

# Create wallpaper metadata
cat > /usr/share/wallpapers/PandaOS/metadata.desktop << 'EOF'
[Desktop Entry]
Name=PandaOS Default
X-KDE-PluginInfo-Name=PandaOS

[Wallpaper]
defaultFileSuffix=.png
EOF

# Set as default wallpaper in Plasma
mkdir -p /etc/skel/.config
cat > /etc/skel/.config/plasmarc << 'EOF'
[Wallpapers]
usersWallpapers=/usr/share/backgrounds/pandaos/default.png
EOF

cat > /etc/skel/.config/plasma-org.kde.plasma.desktop-appletsrc << 'EOF'
[Containments][1]
activityId=
formfactor=0
immutability=1
lastScreen=0
location=0
plugin=org.kde.plasma.folder
wallpaperplugin=org.kde.image

[Containments][1][Wallpaper][org.kde.image][General]
Image=file:///usr/share/backgrounds/pandaos/default.png
SlidePaths=/usr/share/wallpapers
EOF

#===============================================================================
# Install installer branding
#===============================================================================
echo "[PandaOS] Installing installer branding..."

# Ubiquity installer branding
mkdir -p /usr/share/ubiquity/pixmaps
cp "${ASSETS_DIR}/installer/pandaos-installer-logo.png" /usr/share/ubiquity/pixmaps/pandaos-logo.png
ln -sf /usr/share/ubiquity/pixmaps/pandaos-logo.png /usr/share/ubiquity/pixmaps/ubuntu_installed.png 2>/dev/null || true

# Create ubiquity slideshow placeholder
mkdir -p /usr/share/ubiquity-slideshow/slides/screenshots
cp "${ASSETS_DIR}/installer/pandaos-installer-logo.png" /usr/share/ubiquity-slideshow/slides/screenshots/welcome.png 2>/dev/null || true

#===============================================================================
# Configure KDE About System dialog
#===============================================================================
echo "[PandaOS] Configuring KDE About dialog..."

mkdir -p /etc/xdg

cat > /etc/xdg/kcm-about-distrorc << 'EOF'
[General]
Name=PandaOS
Version=1.0
Variant=Bamboo
LogoPath=/usr/share/pixmaps/pandaos-logo.png
Website=https://pandaos.org
EOF

#===============================================================================
# Update icon cache
#===============================================================================
echo "[PandaOS] Updating icon cache..."

gtk-update-icon-cache /usr/share/icons/hicolor 2>/dev/null || true

echo "[PandaOS] Branding complete"
