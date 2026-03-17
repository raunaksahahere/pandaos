#!/bin/bash
#===============================================================================
# PandaOS Chroot Customization Script
# Runs inside the chroot environment to configure the system
#===============================================================================

set -e

SETUP_DIR="/tmp/pandaos-setup"

echo "[PandaOS] Starting chroot customization..."

#===============================================================================
# Configure locale and timezone
#===============================================================================
echo "[PandaOS] Configuring locale and timezone..."

locale-gen en_US.UTF-8
update-locale LANG=en_US.UTF-8

ln -sf /usr/share/zoneinfo/UTC /etc/localtime
echo "UTC" > /etc/timezone

#===============================================================================
# Configure hostname
#===============================================================================
echo "[PandaOS] Setting hostname..."

echo "pandaos" > /etc/hostname
cat > /etc/hosts << EOF
127.0.0.1   localhost
127.0.1.1   pandaos

::1         localhost ip6-localhost ip6-loopback
ff02::1     ip6-allnodes
ff02::2     ip6-allrouters
EOF

#===============================================================================
# Create default user skel configuration
#===============================================================================
echo "[PandaOS] Setting up default user configuration..."

mkdir -p /etc/skel/.config
mkdir -p /etc/skel/.local/share

# Copy Latte Dock configuration to skel
mkdir -p /etc/skel/.config/latte
cp "${SETUP_DIR}/latte/default.layout.latte" /etc/skel/.config/latte/ 2>/dev/null || true
cp "${SETUP_DIR}/latte/lattedockrc" /etc/skel/.config/lattedockrc 2>/dev/null || true

# Copy KDE configuration to skel
cp -r "${SETUP_DIR}/kde/"* /etc/skel/.config/ 2>/dev/null || true

#===============================================================================
# Configure SDDM as default display manager
#===============================================================================
echo "[PandaOS] Configuring SDDM as display manager..."

echo "/usr/sbin/sddm" > /etc/X11/default-display-manager
dpkg-reconfigure -f noninteractive sddm 2>/dev/null || true

#===============================================================================
# Configure Plymouth
#===============================================================================
echo "[PandaOS] Configuring Plymouth..."

update-alternatives --install /usr/share/plymouth/themes/default.plymouth default.plymouth \
    /usr/share/plymouth/themes/pandaos/pandaos.plymouth 200 2>/dev/null || true
update-alternatives --set default.plymouth /usr/share/plymouth/themes/pandaos/pandaos.plymouth 2>/dev/null || true

# Update initramfs
update-initramfs -u -k all 2>/dev/null || true

#===============================================================================
# Boot time optimizations
#===============================================================================
echo "[PandaOS] Applying boot time optimizations..."

# Disable network wait (saves several seconds)
systemctl disable systemd-networkd-wait-online.service 2>/dev/null || true

# Disable ModemManager (not needed for most desktops)
systemctl disable ModemManager.service 2>/dev/null || true

# Reduce systemd timeouts
mkdir -p /etc/systemd/system.conf.d
cat > /etc/systemd/system.conf.d/pandaos-timeouts.conf << 'TIMEOUTEOF'
[Manager]
DefaultTimeoutStartSec=10s
DefaultTimeoutStopSec=10s
TIMEOUTEOF

#===============================================================================
# Enable services
#===============================================================================
echo "[PandaOS] Enabling system services..."

systemctl enable sddm 2>/dev/null || true
systemctl enable NetworkManager 2>/dev/null || true
systemctl enable bluetooth 2>/dev/null || true
systemctl enable cups 2>/dev/null || true

#===============================================================================
# Create autostart entry for Latte Dock
#===============================================================================
echo "[PandaOS] Creating autostart entries..."

mkdir -p /etc/skel/.config/autostart

cat > /etc/skel/.config/autostart/latte-dock.desktop << 'EOF'
[Desktop Entry]
Type=Application
Name=Latte Dock
Exec=latte-dock
X-GNOME-Autostart-enabled=true
X-KDE-autostart-after=panel
EOF

#===============================================================================
# Create first-login setup script
#===============================================================================
cat > /etc/skel/.config/autostart/pandaos-firstrun.desktop << 'EOF'
[Desktop Entry]
Type=Application
Name=PandaOS First Run Setup
Exec=/usr/local/bin/pandaos-firstrun
X-GNOME-Autostart-enabled=true
Hidden=false
NoDisplay=false
X-GNOME-Autostart-Delay=5
EOF

cat > /usr/local/bin/pandaos-firstrun << 'FIRSTRUN'
#!/bin/bash
# PandaOS First Run Setup
# Applies user-specific settings on first login

MARKER="$HOME/.config/.pandaos-firstrun-done"

if [[ -f "$MARKER" ]]; then
    exit 0
fi

# Wait for Plasma to fully load
sleep 5

# Apply Plasma theme settings
kwriteconfig5 --file kdeglobals --group KDE --key LookAndFeelPackage "WhiteSur-dark"
kwriteconfig5 --file kdeglobals --group Icons --key Theme "WhiteSur"
kwriteconfig5 --file kcminputrc --group Mouse --key cursorTheme "WhiteSur-cursors"

# Reload Plasma
qdbus org.kde.KWin /KWin reconfigure 2>/dev/null || true

# Mark as done
touch "$MARKER"

# Remove autostart entry
rm -f "$HOME/.config/autostart/pandaos-firstrun.desktop"
FIRSTRUN

chmod +x /usr/local/bin/pandaos-firstrun

echo "[PandaOS] Chroot customization complete"
