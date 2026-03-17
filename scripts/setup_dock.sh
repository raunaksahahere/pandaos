#!/bin/bash
#===============================================================================
# PandaOS Latte Dock Configuration Script
# Configures Latte Dock with macOS-style bottom dock
#===============================================================================

set -e

SETUP_DIR="/tmp/pandaos-setup"

echo "[PandaOS] Configuring Latte Dock..."

#===============================================================================
# Create Latte Dock layout directory
#===============================================================================
mkdir -p /etc/skel/.config/latte
mkdir -p /usr/share/latte/layouts

#===============================================================================
# Create custom PandaOS Latte layout
#===============================================================================
cat > /etc/skel/.config/latte/PandaOS.layout.latte << 'EOF'
[LayoutSettings]
activities=
backgroundStyle=0
color=blue
icon=start-here-kde
lastUsedActivity=
launchers=
preferredForShortcutsTouched=false
showInMenu=true
version=2

[Containments][1]
activityId=
formfactor=2
immutability=1
lastScreen=0
location=4
plugin=org.kde.latte.containment
wallpaperplugin=org.kde.image

[Containments][1][Applets][2]
immutability=1
plugin=org.kde.latte.plasmoid

[Containments][1][Applets][2][Configuration]
PreloadWeight=0

[Containments][1][Applets][2][Configuration][General]
advanced=false
iconSize=64
launchers=applications:systemsettings.desktop,applications:org.kde.dolphin.desktop,applications:firefox.desktop,applications:org.kde.konsole.desktop,applications:org.kde.kate.desktop
launchersGroup=dockIdentity
zoomLevel=16

[Containments][1][ConfigDialog]
DialogHeight=600
DialogWidth=586

[Containments][1][Configuration]
timerHide=700
timerShow=200

[Containments][1][General]
advanced=false
alignment=10
alignmentUpgraded=true
appletOrder=2
autoSizeEnabled=true
backgroundShadowSize=20
blurEnabled=true
configurationSticker=true
dragActiveWindowEnabled=true
durationTime=x3
editSplash=true
iconSize=64
maxLength=85
panelPosition=10
panelSize=100
panelTransparency=60
plasmaBackgroundForPopups=false
proportionIconSize=6.2
raiseOnActivityChange=false
raiseOnDesktopChange=false
scrollAction=0
shadowColorSolid=#080808
shadowOpacity=60
shadowSize=60
shadows=All
showBarLine=false
showGlow=false
shrinkThickMargins=false
thickMarginBase=8
thickMarginHigh=16
useThemePanel=true
zoomLevel=16
EOF

#===============================================================================
# Create main Latte Dock configuration
#===============================================================================
cat > /etc/skel/.config/lattedockrc << 'EOF'
[General]
currentLayout=PandaOS
lastNonAssignedLayout=PandaOS
memoryUsage=0
showInfoBadgeForUpdateAvailable=false

[PlasmaThemeExtended]
outlineWidth=1

[UniversalSettings]
badges3DStyle=false
canDisableBorders=false
contextMenuActionsAlwaysShown=_layouts,_preferences,_quit
downloadWindowsBootstrap=true
inAdvancedModeForEditSettings=false
isAvailableGeometryBroadcastedToPlasma=true
launchers=
metaPressAndHoldEnabled=false
parabolicSpread=3
screenTrackerInterval=2500
showInfoWindow=true
singleModeLayoutName=PandaOS
thicknessMarginInfluence=26
EOF

#===============================================================================
# Create system-wide layout
#===============================================================================
cp /etc/skel/.config/latte/PandaOS.layout.latte /usr/share/latte/layouts/ 2>/dev/null || true

#===============================================================================
# Set Latte Dock to autostart
#===============================================================================
mkdir -p /etc/skel/.config/autostart

cat > /etc/skel/.config/autostart/org.kde.latte-dock.desktop << 'EOF'
[Desktop Entry]
Type=Application
Name=Latte Dock
GenericName=Dock
Comment=Latte is a dock based on plasma frameworks
Exec=latte-dock
Icon=latte-dock
X-GNOME-Autostart-enabled=true
X-KDE-autostart-after=panel
X-KDE-autostart-phase=2
StartupNotify=false
NoDisplay=false
Hidden=false
X-GNOME-Autostart-Delay=3
EOF

#===============================================================================
# Configure KDE to not use default panel (since we use Latte)
#===============================================================================
mkdir -p /etc/skel/.config/plasma-org.kde.plasma.desktop-appletsrc.d

cat > /etc/skel/.config/plasmashellrc << 'EOF'
[PlasmaViews][Panel 1]
floating=0

[PlasmaViews][Panel 1][Defaults]
thickness=44

[PlasmaViews][Panel 1][Horizontal1920]
thickness=0
EOF

echo "[PandaOS] Latte Dock configuration complete"
