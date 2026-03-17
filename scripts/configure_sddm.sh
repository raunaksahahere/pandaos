#!/bin/bash
#===============================================================================
# PandaOS SDDM Configuration Script
# Configures SDDM login screen with macOS-inspired design
#===============================================================================

set -e

SETUP_DIR="/tmp/pandaos-setup"
ASSETS_DIR="${SETUP_DIR}/assets"
SDDM_THEME_DIR="/usr/share/sddm/themes/pandaos"

echo "[PandaOS] Configuring SDDM login screen..."

#===============================================================================
# Create SDDM theme directory
#===============================================================================
mkdir -p "${SDDM_THEME_DIR}"

#===============================================================================
# Copy and prepare assets
#===============================================================================
cp "${ASSETS_DIR}/login/pandaos-login-background.png" "${SDDM_THEME_DIR}/background.png"
cp "${ASSETS_DIR}/logo/pandaos-logo.png" "${SDDM_THEME_DIR}/logo.png"

#===============================================================================
# Create theme metadata
#===============================================================================
cat > "${SDDM_THEME_DIR}/metadata.desktop" << 'EOF'
[SddmGreeterTheme]
Name=PandaOS
Description=PandaOS login theme with macOS-inspired design
Author=PandaOS Team
Version=1.0
Website=https://pandaos.org
Screenshot=preview.png
MainScript=Main.qml
ConfigFile=theme.conf
TranslationsDirectory=translations
Type=sddm-theme
EOF

#===============================================================================
# Create theme configuration
#===============================================================================
cat > "${SDDM_THEME_DIR}/theme.conf" << 'EOF'
[General]
Background=background.png
Logo=logo.png
DimBackgroundImage=0.3
BlurRadius=64

ScreenWidth=1920
ScreenHeight=1080

FormPosition=center
BackgroundFillMode=aspect

HaveFormBackground=true
FormBackgroundColor=#2d2d2d
FormBackgroundOpacity=0.85

HeaderTextColor=#ffffff
HeaderText=Welcome to PandaOS

AccentColor=#0a84ff
AccentColorHover=#409cff

MainColor=#ffffff
MainColorDimmed=#888888

InputColor=#3a3a3a
InputColorHover=#4a4a4a
InputTextColor=#ffffff
InputBorderColor=#555555
InputBorderWidth=1
InputRadius=8

ButtonColor=#0a84ff
ButtonColorHover=#409cff
ButtonColorPressed=#0060df
ButtonTextColor=#ffffff
ButtonRadius=8

RoundAvatar=true
AvatarBorderColor=#555555
AvatarBorderWidth=2

FontFamily=Noto Sans
FontSize=14
FontBold=false

DateFormat=dddd, MMMM d
TimeFormat=h:mm AP
EOF

#===============================================================================
# Create Main QML file
#===============================================================================
cat > "${SDDM_THEME_DIR}/Main.qml" << 'QMLEOF'
import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import QtGraphicalEffects 1.15
import SddmComponents 2.0

Rectangle {
    id: root
    width: 1920
    height: 1080
    
    property string configBackground: config.Background || "background.png"
    property string configLogo: config.Logo || "logo.png"
    property real configBlurRadius: config.BlurRadius || 64
    property real configDimBackground: config.DimBackgroundImage || 0.3
    property string configAccentColor: config.AccentColor || "#0a84ff"
    property string configFormBgColor: config.FormBackgroundColor || "#2d2d2d"
    property real configFormBgOpacity: config.FormBackgroundOpacity || 0.85

    // Background image with blur
    Image {
        id: backgroundImage
        source: configBackground
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        smooth: true
        
        layer.enabled: true
        layer.effect: FastBlur {
            radius: configBlurRadius
        }
    }
    
    // Background overlay for dimming
    Rectangle {
        anchors.fill: parent
        color: "#000000"
        opacity: configDimBackground
    }
    
    // Date and time display (top right)
    Column {
        anchors {
            top: parent.top
            right: parent.right
            margins: 40
        }
        spacing: 5
        
        Text {
            id: timeText
            anchors.right: parent.right
            font.family: config.FontFamily || "Noto Sans"
            font.pixelSize: 48
            font.weight: Font.Light
            color: "#ffffff"
            
            function updateTime() {
                text = Qt.formatTime(new Date(), config.TimeFormat || "h:mm AP")
            }
        }
        
        Text {
            id: dateText
            anchors.right: parent.right
            font.family: config.FontFamily || "Noto Sans"
            font.pixelSize: 18
            color: "#cccccc"
            
            function updateDate() {
                text = Qt.formatDate(new Date(), config.DateFormat || "dddd, MMMM d")
            }
        }
        
        Timer {
            interval: 1000
            running: true
            repeat: true
            triggeredOnStart: true
            onTriggered: {
                timeText.updateTime()
                dateText.updateDate()
            }
        }
    }
    
    // Login form container
    Rectangle {
        id: loginContainer
        width: 380
        height: 420
        anchors.centerIn: parent
        color: configFormBgColor
        opacity: configFormBgOpacity
        radius: 16
        
        layer.enabled: true
        layer.effect: DropShadow {
            horizontalOffset: 0
            verticalOffset: 8
            radius: 24
            samples: 49
            color: "#40000000"
        }
    }
    
    // Login form content
    Column {
        anchors.centerIn: parent
        width: 320
        spacing: 20
        
        // Logo
        Image {
            id: logoImage
            source: configLogo
            width: 80
            height: 80
            fillMode: Image.PreserveAspectFit
            anchors.horizontalCenter: parent.horizontalCenter
            
            layer.enabled: true
            layer.effect: DropShadow {
                horizontalOffset: 0
                verticalOffset: 2
                radius: 8
                samples: 17
                color: "#40000000"
            }
        }
        
        // Welcome text
        Text {
            text: config.HeaderText || "Welcome"
            font.family: config.FontFamily || "Noto Sans"
            font.pixelSize: 24
            font.weight: Font.DemiBold
            color: "#ffffff"
            anchors.horizontalCenter: parent.horizontalCenter
        }
        
        // User selection
        ComboBox {
            id: userSelect
            width: parent.width
            height: 48
            model: userModel
            textRole: "name"
            currentIndex: userModel.lastIndex
            
            background: Rectangle {
                color: config.InputColor || "#3a3a3a"
                radius: config.InputRadius || 8
                border.color: config.InputBorderColor || "#555555"
                border.width: config.InputBorderWidth || 1
            }
            
            contentItem: Text {
                text: userSelect.displayText
                color: config.InputTextColor || "#ffffff"
                font.family: config.FontFamily || "Noto Sans"
                font.pixelSize: config.FontSize || 14
                verticalAlignment: Text.AlignVCenter
                leftPadding: 16
            }
            
            delegate: ItemDelegate {
                width: userSelect.width
                height: 44
                
                contentItem: Text {
                    text: model.name
                    color: "#ffffff"
                    font.family: config.FontFamily || "Noto Sans"
                    font.pixelSize: config.FontSize || 14
                    verticalAlignment: Text.AlignVCenter
                }
                
                background: Rectangle {
                    color: highlighted ? configAccentColor : "#3a3a3a"
                    radius: 4
                }
                
                highlighted: userSelect.highlightedIndex === index
            }
        }
        
        // Password field
        TextField {
            id: passwordField
            width: parent.width
            height: 48
            placeholderText: "Password"
            echoMode: TextInput.Password
            font.family: config.FontFamily || "Noto Sans"
            font.pixelSize: config.FontSize || 14
            color: config.InputTextColor || "#ffffff"
            
            background: Rectangle {
                color: passwordField.activeFocus ? 
                    (config.InputColorHover || "#4a4a4a") : 
                    (config.InputColor || "#3a3a3a")
                radius: config.InputRadius || 8
                border.color: passwordField.activeFocus ? 
                    configAccentColor : (config.InputBorderColor || "#555555")
                border.width: config.InputBorderWidth || 1
            }
            
            Keys.onEnterPressed: loginButton.clicked()
            Keys.onReturnPressed: loginButton.clicked()
        }
        
        // Login button
        Button {
            id: loginButton
            width: parent.width
            height: 48
            text: "Log In"
            
            contentItem: Text {
                text: loginButton.text
                color: config.ButtonTextColor || "#ffffff"
                font.family: config.FontFamily || "Noto Sans"
                font.pixelSize: config.FontSize || 14
                font.weight: Font.DemiBold
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
            
            background: Rectangle {
                color: loginButton.pressed ? 
                    (config.ButtonColorPressed || "#0060df") :
                    (loginButton.hovered ? 
                        (config.ButtonColorHover || "#409cff") : 
                        (config.ButtonColor || "#0a84ff"))
                radius: config.ButtonRadius || 8
            }
            
            onClicked: {
                sddm.login(userSelect.currentText, passwordField.text, sessionSelect.currentIndex)
            }
        }
        
        // Session selection
        ComboBox {
            id: sessionSelect
            width: parent.width
            height: 40
            model: sessionModel
            textRole: "name"
            currentIndex: sessionModel.lastIndex
            
            background: Rectangle {
                color: "transparent"
                radius: config.InputRadius || 8
                border.color: "#444444"
                border.width: 1
            }
            
            contentItem: Text {
                text: "Session: " + sessionSelect.displayText
                color: "#888888"
                font.family: config.FontFamily || "Noto Sans"
                font.pixelSize: 12
                verticalAlignment: Text.AlignVCenter
                leftPadding: 12
            }
        }
        
        // Error message
        Text {
            id: errorMessage
            width: parent.width
            text: ""
            color: "#ff6b6b"
            font.family: config.FontFamily || "Noto Sans"
            font.pixelSize: 12
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
        }
    }
    
    // Power buttons (bottom right)
    Row {
        anchors {
            bottom: parent.bottom
            right: parent.right
            margins: 30
        }
        spacing: 20
        
        // Suspend button
        ToolButton {
            id: suspendButton
            width: 40
            height: 40
            icon.source: "suspend.svg"
            icon.color: "#888888"
            
            background: Rectangle {
                color: suspendButton.hovered ? "#333333" : "transparent"
                radius: 20
            }
            
            onClicked: sddm.suspend()
        }
        
        // Restart button
        ToolButton {
            id: restartButton
            width: 40
            height: 40
            icon.source: "restart.svg"
            icon.color: "#888888"
            
            background: Rectangle {
                color: restartButton.hovered ? "#333333" : "transparent"
                radius: 20
            }
            
            onClicked: sddm.reboot()
        }
        
        // Shutdown button
        ToolButton {
            id: shutdownButton
            width: 40
            height: 40
            icon.source: "shutdown.svg"
            icon.color: "#888888"
            
            background: Rectangle {
                color: shutdownButton.hovered ? "#333333" : "transparent"
                radius: 20
            }
            
            onClicked: sddm.powerOff()
        }
    }
    
    // Handle login errors
    Connections {
        target: sddm
        function onLoginFailed() {
            passwordField.text = ""
            errorMessage.text = "Invalid username or password"
            passwordField.focus = true
        }
        
        function onLoginSucceeded() {
            errorMessage.text = ""
        }
    }
    
    // Set initial focus
    Component.onCompleted: {
        passwordField.focus = true
    }
}
QMLEOF

#===============================================================================
# Create SVG icons for power buttons
#===============================================================================
cat > "${SDDM_THEME_DIR}/shutdown.svg" << 'SVGEOF'
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
  <path d="M18.36 6.64a9 9 0 1 1-12.73 0"/>
  <line x1="12" y1="2" x2="12" y2="12"/>
</svg>
SVGEOF

cat > "${SDDM_THEME_DIR}/restart.svg" << 'SVGEOF'
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
  <polyline points="23 4 23 10 17 10"/>
  <path d="M20.49 15a9 9 0 1 1-2.12-9.36L23 10"/>
</svg>
SVGEOF

cat > "${SDDM_THEME_DIR}/suspend.svg" << 'SVGEOF'
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
  <path d="M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z"/>
</svg>
SVGEOF

#===============================================================================
# Configure SDDM to use PandaOS theme
#===============================================================================
echo "[PandaOS] Setting SDDM theme to PandaOS..."

mkdir -p /etc/sddm.conf.d

cat > /etc/sddm.conf.d/pandaos.conf << 'EOF'
[Theme]
Current=pandaos
CursorTheme=WhiteSur-cursors

[General]
InputMethod=
Numlock=none

[Users]
MaximumUid=60000
MinimumUid=1000
RememberLastUser=true
RememberLastSession=true

[X11]
MinimumVT=7
EOF

# Also set in main config
cat > /etc/sddm.conf << 'EOF'
[Theme]
Current=pandaos
CursorTheme=WhiteSur-cursors

[Users]
RememberLastUser=true
RememberLastSession=true
EOF

echo "[PandaOS] SDDM configuration complete"
