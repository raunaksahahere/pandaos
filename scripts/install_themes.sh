#!/bin/bash
#===============================================================================
# PandaOS Theme Installation Script
# Downloads and installs WhiteSur theme suite for macOS-style appearance
#===============================================================================

set -e

SETUP_DIR="/tmp/pandaos-setup"
THEME_DIR="/usr/share/themes"
ICON_DIR="/usr/share/icons"
PLASMA_THEME_DIR="/usr/share/plasma/look-and-feel"
AURORAE_DIR="/usr/share/aurorae/themes"
KVANTUM_DIR="/usr/share/Kvantum"

echo "[PandaOS] Installing macOS-style themes..."

#===============================================================================
# Create theme directories
#===============================================================================
mkdir -p "${THEME_DIR}"
mkdir -p "${ICON_DIR}"
mkdir -p "${PLASMA_THEME_DIR}"
mkdir -p "${AURORAE_DIR}"
mkdir -p "${KVANTUM_DIR}"
mkdir -p /usr/share/color-schemes

#===============================================================================
# Download and install WhiteSur KDE theme
#===============================================================================
echo "[PandaOS] Downloading WhiteSur KDE theme..."

cd /tmp

# Clone WhiteSur KDE theme
if [[ ! -d "WhiteSur-kde" ]]; then
    git clone --depth=1 https://github.com/vinceliuice/WhiteSur-kde.git
fi

cd WhiteSur-kde
./install.sh -c dark -t all

#===============================================================================
# Download and install WhiteSur GTK theme
#===============================================================================
echo "[PandaOS] Downloading WhiteSur GTK theme..."

cd /tmp

if [[ ! -d "WhiteSur-gtk-theme" ]]; then
    git clone --depth=1 https://github.com/vinceliuice/WhiteSur-gtk-theme.git
fi

cd WhiteSur-gtk-theme
./install.sh -c Dark -t default -l --round

#===============================================================================
# Download and install WhiteSur icon theme
#===============================================================================
echo "[PandaOS] Downloading WhiteSur icon theme..."

cd /tmp

if [[ ! -d "WhiteSur-icon-theme" ]]; then
    git clone --depth=1 https://github.com/vinceliuice/WhiteSur-icon-theme.git
fi

cd WhiteSur-icon-theme
./install.sh -t default

#===============================================================================
# Download and install WhiteSur cursor theme
#===============================================================================
echo "[PandaOS] Downloading WhiteSur cursor theme..."

cd /tmp

if [[ ! -d "WhiteSur-cursors" ]]; then
    git clone --depth=1 https://github.com/vinceliuice/WhiteSur-cursors.git
fi

cd WhiteSur-cursors
./install.sh

#===============================================================================
# Install Kvantum theme manager
#===============================================================================
echo "[PandaOS] Installing Kvantum..."

apt-get install -y qt5-style-kvantum qt5-style-kvantum-themes 2>/dev/null || true

#===============================================================================
# Create default KDE configuration
#===============================================================================
echo "[PandaOS] Creating default KDE configuration..."

mkdir -p /etc/skel/.config

# Global KDE settings
cat > /etc/skel/.config/kdeglobals << 'EOF'
[General]
ColorScheme=WhiteSurDark
Name=WhiteSur-dark
widgetStyle=kvantum

[Icons]
Theme=WhiteSur

[KDE]
LookAndFeelPackage=com.github.vinceliuice.WhiteSur-dark
SingleClick=false
widgetStyle=kvantum
EOF

# Plasma desktop configuration
cat > /etc/skel/.config/plasmarc << 'EOF'
[Theme]
name=WhiteSur-dark
EOF

# Window decoration configuration
cat > /etc/skel/.config/kwinrc << 'EOF'
[org.kde.kdecoration2]
library=org.kde.kwin.aurorae
theme=__aurorae__svg__WhiteSur-dark

[Compositing]
Backend=OpenGL
Enabled=true
GLCore=true
OpenGLIsUnsafe=false

[Effect-Blur]
BlurStrength=10
NoiseStrength=0

[Effect-PresentWindows]
BorderActivate=9

[Plugins]
blurEnabled=true
contrastEnabled=true
slideEnabled=true
EOF

# Cursor configuration
cat > /etc/skel/.config/kcminputrc << 'EOF'
[Mouse]
cursorSize=24
cursorTheme=WhiteSur-cursors
EOF

# GTK2 configuration
cat > /etc/skel/.gtkrc-2.0 << 'EOF'
gtk-theme-name="WhiteSur-Dark"
gtk-icon-theme-name="WhiteSur"
gtk-font-name="Noto Sans 10"
gtk-cursor-theme-name="WhiteSur-cursors"
gtk-cursor-theme-size=24
gtk-toolbar-style=GTK_TOOLBAR_BOTH_HORIZ
gtk-toolbar-icon-size=GTK_ICON_SIZE_LARGE_TOOLBAR
gtk-button-images=0
gtk-menu-images=0
gtk-enable-event-sounds=1
gtk-enable-input-feedback-sounds=0
gtk-xft-antialias=1
gtk-xft-hinting=1
gtk-xft-hintstyle="hintslight"
gtk-xft-rgba="rgb"
EOF

# GTK3 configuration
mkdir -p /etc/skel/.config/gtk-3.0
cat > /etc/skel/.config/gtk-3.0/settings.ini << 'EOF'
[Settings]
gtk-theme-name=WhiteSur-Dark
gtk-icon-theme-name=WhiteSur
gtk-font-name=Noto Sans 10
gtk-cursor-theme-name=WhiteSur-cursors
gtk-cursor-theme-size=24
gtk-toolbar-style=GTK_TOOLBAR_BOTH_HORIZ
gtk-toolbar-icon-size=GTK_ICON_SIZE_LARGE_TOOLBAR
gtk-button-images=0
gtk-menu-images=0
gtk-enable-event-sounds=1
gtk-enable-input-feedback-sounds=0
gtk-xft-antialias=1
gtk-xft-hinting=1
gtk-xft-hintstyle=hintslight
gtk-xft-rgba=rgb
gtk-application-prefer-dark-theme=1
EOF

# GTK4 configuration
mkdir -p /etc/skel/.config/gtk-4.0
cat > /etc/skel/.config/gtk-4.0/settings.ini << 'EOF'
[Settings]
gtk-theme-name=WhiteSur-Dark
gtk-icon-theme-name=WhiteSur
gtk-cursor-theme-name=WhiteSur-cursors
gtk-cursor-theme-size=24
gtk-application-prefer-dark-theme=1
EOF

# Kvantum configuration
mkdir -p /etc/skel/.config/Kvantum
cat > /etc/skel/.config/Kvantum/kvantum.kvconfig << 'EOF'
[General]
theme=WhiteSur-dark
EOF

#===============================================================================
# Cleanup
#===============================================================================
echo "[PandaOS] Cleaning up theme installation files..."

rm -rf /tmp/WhiteSur-kde
rm -rf /tmp/WhiteSur-gtk-theme
rm -rf /tmp/WhiteSur-icon-theme
rm -rf /tmp/WhiteSur-cursors

echo "[PandaOS] Theme installation complete"
