# THIS IS STILL A DEVELOPMENT PROJECT






# PandaOS Build System

Complete automated build system for PandaOS - a custom Linux distribution with Windows workflow and macOS aesthetics.

## Quick Start

```bash
# Make scripts executable
chmod +x build.sh scripts/*.sh

# Build the ISO (requires root)
sudo ./build.sh
```

## Output

```
PandaOS.iso
```

## Requirements

- Ubuntu/Debian build host
- ~15GB free disk space
- Internet connection
- Root privileges

## Directory Structure

```
PandaOS/
├── assets/                    # Branding assets
│   ├── logo/
│   ├── boot/
│   ├── wallpapers/
│   ├── login/
│   └── installer/
├── config/                    # Configuration
│   ├── packages.list
│   ├── latte/
│   ├── kde/
│   ├── plymouth/
│   └── sddm/
├── scripts/                   # Build scripts
│   ├── apply_branding.sh
│   ├── chroot_customize.sh
│   ├── configure_sddm.sh
│   ├── create_plymouth_theme.sh
│   ├── install_themes.sh
│   └── setup_dock.sh
└── build.sh                   # Main entry point
```

## Features

- **Base**: Ubuntu LTS (Noble)
- **Desktop**: KDE Plasma
- **Dock**: Latte Dock (macOS-style)
- **Theme**: WhiteSur (dark)
- **Boot**: Custom Plymouth splash
- **Login**: Custom SDDM theme

## Testing

```bash
# QEMU
qemu-system-x86_64 -enable-kvm -m 4096 -cdrom PandaOS.iso

# VirtualBox
# Create VM, attach ISO, boot
```

## License

MIT
