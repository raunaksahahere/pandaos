#!/bin/bash
#===============================================================================
# PandaOS Plymouth Theme Creation Script
# Creates a custom boot splash theme with the PandaOS logo
#===============================================================================

set -e

SETUP_DIR="/tmp/pandaos-setup"
ASSETS_DIR="${SETUP_DIR}/assets"
THEME_DIR="/usr/share/plymouth/themes/pandaos"

echo "[PandaOS] Creating Plymouth boot splash theme..."

#===============================================================================
# Create theme directory
#===============================================================================
mkdir -p "${THEME_DIR}"

#===============================================================================
# Install boot logo
#===============================================================================
cp "${ASSETS_DIR}/boot/pandaos-boot-logo.png" "${THEME_DIR}/logo.png"

#===============================================================================
# Create Plymouth theme script
#===============================================================================
cat > "${THEME_DIR}/pandaos.script" << 'PLYMOUTH_SCRIPT'
# PandaOS Plymouth Theme Script
# Displays centered logo with fade animation and loading indicator

# Set background color (dark gray)
Window.SetBackgroundTopColor(0.10, 0.10, 0.12);
Window.SetBackgroundBottomColor(0.05, 0.05, 0.07);

# Load and display logo
logo.image = Image("logo.png");
logo.sprite = Sprite(logo.image);

# Calculate center position
logo.x = Window.GetWidth() / 2 - logo.image.GetWidth() / 2;
logo.y = Window.GetHeight() / 2 - logo.image.GetHeight() / 2 - 50;
logo.sprite.SetPosition(logo.x, logo.y, 10000);
logo.sprite.SetOpacity(1);

# Progress bar settings
progress_bar.original_image = Image("progress-bar.png");
progress_bar.sprite = Sprite();
progress_bar.x = Window.GetWidth() / 2 - 150;
progress_bar.y = Window.GetHeight() / 2 + logo.image.GetHeight() / 2 + 20;
progress_bar.sprite.SetPosition(progress_bar.x, progress_bar.y, 10000);

# Spinner animation
spinner.image_count = 36;
spinner.current_image = 0;
spinner.images = [];
spinner.x = Window.GetWidth() / 2 - 16;
spinner.y = progress_bar.y + 10;

# Create spinner frames
for (i = 0; i < spinner.image_count; i++) {
    spinner.images[i] = Image("spinner-" + i + ".png");
}

spinner.sprite = Sprite();
spinner.sprite.SetPosition(spinner.x, spinner.y, 10001);

# Animation callback for spinner
fun refresh_callback() {
    spinner.current_image = (spinner.current_image + 1) % spinner.image_count;
    spinner.sprite.SetImage(spinner.images[spinner.current_image]);
}
Plymouth.SetRefreshFunction(refresh_callback);

# Progress callback
fun progress_callback(duration, progress) {
    if (progress_bar.original_image) {
        new_width = progress_bar.original_image.GetWidth() * progress;
        if (new_width > 0) {
            progress_bar.image = progress_bar.original_image.Scale(new_width, progress_bar.original_image.GetHeight());
            progress_bar.sprite.SetImage(progress_bar.image);
        }
    }
}
Plymouth.SetBootProgressFunction(progress_callback);

# Message display
fun message_callback(text) {
    message.image = Image.Text(text, 0.8, 0.8, 0.8, "Noto Sans 12");
    message.sprite = Sprite(message.image);
    message.x = Window.GetWidth() / 2 - message.image.GetWidth() / 2;
    message.y = Window.GetHeight() - 50;
    message.sprite.SetPosition(message.x, message.y, 10000);
}
Plymouth.SetMessageFunction(message_callback);

# Password prompt
fun display_password_callback(prompt, bullets) {
    password.image = Image.Text(prompt, 1.0, 1.0, 1.0, "Noto Sans 14");
    password.sprite = Sprite(password.image);
    password.x = Window.GetWidth() / 2 - password.image.GetWidth() / 2;
    password.y = Window.GetHeight() / 2 + 150;
    password.sprite.SetPosition(password.x, password.y, 10000);
    
    bullet_string = "";
    for (i = 0; i < bullets; i++) {
        bullet_string += "●";
    }
    
    entry.image = Image.Text(bullet_string, 1.0, 1.0, 1.0, "Noto Sans 16");
    entry.sprite = Sprite(entry.image);
    entry.x = Window.GetWidth() / 2 - entry.image.GetWidth() / 2;
    entry.y = password.y + 30;
    entry.sprite.SetPosition(entry.x, entry.y, 10000);
}
Plymouth.SetDisplayPasswordFunction(display_password_callback);

# Quit callback
fun quit_callback() {
    logo.sprite.SetOpacity(0);
}
Plymouth.SetQuitFunction(quit_callback);
PLYMOUTH_SCRIPT

#===============================================================================
# Create Plymouth theme description
#===============================================================================
cat > "${THEME_DIR}/pandaos.plymouth" << 'EOF'
[Plymouth Theme]
Name=PandaOS
Description=PandaOS boot splash with centered logo and modern design
ModuleName=script

[script]
ImageDir=/usr/share/plymouth/themes/pandaos
ScriptFile=/usr/share/plymouth/themes/pandaos/pandaos.script
EOF

#===============================================================================
# Create progress bar image
#===============================================================================
# Generate a simple progress bar using ImageMagick if available, otherwise use a placeholder
if command -v convert &> /dev/null; then
    convert -size 300x6 xc:'#ffffff' "${THEME_DIR}/progress-bar.png"
else
    # Create a simple 1x1 white pixel as fallback
    printf '\x89PNG\r\n\x1a\n\x00\x00\x00\rIHDR\x00\x00\x01,\x00\x00\x00\x06\x08\x02\x00\x00\x00\xf7\xaf\xc5P\x00\x00\x00\x1eIDATx\x9cc\xfc\xff\xff?\x03\x10\x00\x00\xff\xff\x03\x00\x05\xfe\x02\xfe\xdc\xcc\xdb\xf7\x00\x00\x00\x00IEND\xaeB`\x82' > "${THEME_DIR}/progress-bar.png"
fi

#===============================================================================
# Create spinner frames
#===============================================================================
# Generate spinner frames if ImageMagick is available
if command -v convert &> /dev/null; then
    for i in $(seq 0 35); do
        angle=$((i * 10))
        convert -size 32x32 xc:transparent \
            -fill '#ffffff' -stroke '#ffffff' -strokewidth 2 \
            -draw "arc 2,2 30,30 ${angle},$((angle + 60))" \
            "${THEME_DIR}/spinner-${i}.png"
    done
else
    # Create placeholder spinner frames
    for i in $(seq 0 35); do
        cp "${ASSETS_DIR}/boot/pandaos-boot-logo.png" "${THEME_DIR}/spinner-${i}.png" 2>/dev/null || \
        touch "${THEME_DIR}/spinner-${i}.png"
    done
fi

#===============================================================================
# Install Plymouth theme
#===============================================================================
echo "[PandaOS] Installing Plymouth theme..."

# Update alternatives
update-alternatives --install /usr/share/plymouth/themes/default.plymouth default.plymouth \
    "${THEME_DIR}/pandaos.plymouth" 200

# Set as default theme
update-alternatives --set default.plymouth "${THEME_DIR}/pandaos.plymouth"

# Configure Plymouth in initramfs
if [[ -f /etc/plymouth/plymouthd.conf ]]; then
    sed -i 's/Theme=.*/Theme=pandaos/' /etc/plymouth/plymouthd.conf
else
    mkdir -p /etc/plymouth
    cat > /etc/plymouth/plymouthd.conf << 'EOF'
[Daemon]
Theme=pandaos
ShowDelay=0
DeviceTimeout=5
EOF
fi

# Add Plymouth to kernel command line
if [[ -f /etc/default/grub ]]; then
    sed -i 's/GRUB_CMDLINE_LINUX_DEFAULT="\(.*\)"/GRUB_CMDLINE_LINUX_DEFAULT="quiet splash \1"/' /etc/default/grub
    sed -i 's/  / /g' /etc/default/grub
fi

# Update initramfs
update-initramfs -u -k all 2>/dev/null || true

echo "[PandaOS] Plymouth theme creation complete"
