#!/bin/bash
#===============================================================================
# PandaOS Build System - Main Build Script
# Generates a bootable PandaOS ISO based on Ubuntu LTS with KDE Plasma
#===============================================================================

set -e

# Configuration
DISTRO_NAME="PandaOS"
DISTRO_VERSION="1.0"
DISTRO_CODENAME="bamboo"
ISO_NAME="PandaOS.iso"
BUILD_DIR="$(pwd)/build"
CHROOT_DIR="${BUILD_DIR}/chroot"
ISO_DIR="${BUILD_DIR}/iso"
SCRIPTS_DIR="$(pwd)/scripts"
CONFIG_DIR="$(pwd)/config"
ASSETS_DIR="$(pwd)/assets"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log_info() { echo -e "${GREEN}[INFO]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }

#===============================================================================
# Check requirements
#===============================================================================
check_requirements() {
    log_info "Checking build requirements..."
    
    if [[ $EUID -ne 0 ]]; then
        log_error "This script must be run as root"
        exit 1
    fi
    
    local required_tools=(debootstrap xorriso squashfs-tools genisoimage wget git grub-pc-bin grub-efi-amd64-bin)
    for tool in "${required_tools[@]}"; do
        if ! command -v "$tool" &> /dev/null; then
            log_warn "$tool not found, installing..."
            apt-get install -y "$tool"
        fi
    done
    
    # Check for required assets
    local required_assets=(
        "assets/logo/pandaos-logo.png"
        "assets/boot/pandaos-boot-logo.png"
        "assets/wallpapers/pandaos-wallpaper-default.png"
        "assets/login/pandaos-login-background.png"
        "assets/installer/pandaos-installer-logo.png"
    )
    
    for asset in "${required_assets[@]}"; do
        if [[ ! -f "$asset" ]]; then
            log_error "Required asset not found: $asset"
            exit 1
        fi
    done
    
    log_info "All requirements satisfied"
}

#===============================================================================
# Setup build environment
#===============================================================================
setup_build_env() {
    log_info "Setting up build environment..."
    
    # Clean previous build
    rm -rf "${BUILD_DIR}"
    mkdir -p "${BUILD_DIR}" "${CHROOT_DIR}" "${ISO_DIR}"
    mkdir -p "${ISO_DIR}"/{casper,isolinux,install,.disk}
    
    log_info "Build environment ready"
}

#===============================================================================
# Bootstrap base system
#===============================================================================
bootstrap_base() {
    log_info "Bootstrapping Ubuntu base system..."
    
    debootstrap --arch=amd64 noble "${CHROOT_DIR}" http://archive.ubuntu.com/ubuntu/
    
    # Setup chroot environment
    mount --bind /dev "${CHROOT_DIR}/dev"
    mount --bind /dev/pts "${CHROOT_DIR}/dev/pts"
    mount -t proc proc "${CHROOT_DIR}/proc"
    mount -t sysfs sysfs "${CHROOT_DIR}/sys"
    
    # Copy resolv.conf for network access
    cp /etc/resolv.conf "${CHROOT_DIR}/etc/resolv.conf"
    
    log_info "Base system bootstrapped"
}

#===============================================================================
# Configure chroot repositories
#===============================================================================
configure_repositories() {
    log_info "Configuring repositories..."
    
    cat > "${CHROOT_DIR}/etc/apt/sources.list" << 'EOF'
deb http://archive.ubuntu.com/ubuntu/ noble main restricted universe multiverse
deb http://archive.ubuntu.com/ubuntu/ noble-updates main restricted universe multiverse
deb http://archive.ubuntu.com/ubuntu/ noble-security main restricted universe multiverse
deb http://archive.ubuntu.com/ubuntu/ noble-backports main restricted universe multiverse
EOF
    
    chroot "${CHROOT_DIR}" apt-get update
    log_info "Repositories configured"
}

#===============================================================================
# Install packages
#===============================================================================
install_packages() {
    log_info "Updating APT package lists..."
    
    chroot "${CHROOT_DIR}" apt-get update
    
    log_info "Installing packages..."
    
    local packages=$(grep -v '^#' "${CONFIG_DIR}/packages.list" | grep -v '^$')
    
    chroot "${CHROOT_DIR}" apt-get install -y --no-install-recommends $packages
    
    log_info "Packages installed"
}

#===============================================================================
# Copy and run customization scripts
#===============================================================================
run_customization_scripts() {
    log_info "Running customization scripts..."
    
    # Copy scripts to chroot
    mkdir -p "${CHROOT_DIR}/tmp/pandaos-setup"
    cp -r "${SCRIPTS_DIR}"/* "${CHROOT_DIR}/tmp/pandaos-setup/"
    cp -r "${CONFIG_DIR}"/* "${CHROOT_DIR}/tmp/pandaos-setup/"
    cp -r "${ASSETS_DIR}" "${CHROOT_DIR}/tmp/pandaos-setup/"
    
    # Make scripts executable
    chmod +x "${CHROOT_DIR}"/tmp/pandaos-setup/*.sh
    
    # Run chroot customization script
    chroot "${CHROOT_DIR}" /bin/bash /tmp/pandaos-setup/chroot_customize.sh
    
    log_info "Customization complete"
}

#===============================================================================
# Apply branding
#===============================================================================
apply_branding() {
    log_info "Applying PandaOS branding..."
    
    chroot "${CHROOT_DIR}" /bin/bash /tmp/pandaos-setup/apply_branding.sh
    
    log_info "Branding applied"
}

#===============================================================================
# Install themes
#===============================================================================
install_themes() {
    log_info "Installing themes..."
    
    chroot "${CHROOT_DIR}" /bin/bash /tmp/pandaos-setup/install_themes.sh
    
    log_info "Themes installed"
}

#===============================================================================
# Configure Plymouth
#===============================================================================
configure_plymouth() {
    log_info "Configuring Plymouth boot splash..."
    
    chroot "${CHROOT_DIR}" /bin/bash /tmp/pandaos-setup/create_plymouth_theme.sh
    
    log_info "Plymouth configured"
}

#===============================================================================
# Configure SDDM
#===============================================================================
configure_sddm() {
    log_info "Configuring SDDM login screen..."
    
    chroot "${CHROOT_DIR}" /bin/bash /tmp/pandaos-setup/configure_sddm.sh
    
    log_info "SDDM configured"
}

#===============================================================================
# Setup Latte Dock
#===============================================================================
setup_dock() {
    log_info "Setting up Latte Dock..."
    
    chroot "${CHROOT_DIR}" /bin/bash /tmp/pandaos-setup/setup_dock.sh
    
    log_info "Latte Dock configured"
}

#===============================================================================
# Cleanup chroot
#===============================================================================
cleanup_chroot() {
    log_info "Cleaning up chroot..."
    
    chroot "${CHROOT_DIR}" apt-get clean
    chroot "${CHROOT_DIR}" apt-get autoremove -y
    rm -rf "${CHROOT_DIR}/tmp/pandaos-setup"
    rm -f "${CHROOT_DIR}/etc/resolv.conf"
    
    # Unmount filesystems
    umount "${CHROOT_DIR}/sys" 2>/dev/null || true
    umount "${CHROOT_DIR}/proc" 2>/dev/null || true
    umount "${CHROOT_DIR}/dev/pts" 2>/dev/null || true
    umount "${CHROOT_DIR}/dev" 2>/dev/null || true
    
    log_info "Chroot cleaned"
}

#===============================================================================
# Create squashfs filesystem
#===============================================================================
create_squashfs() {
    log_info "Creating squashfs filesystem..."
    
    mksquashfs "${CHROOT_DIR}" "${ISO_DIR}/casper/filesystem.squashfs" \
        -comp zstd -Xcompression-level 15
    
    # Create filesystem.size
    du -sx --block-size=1 "${CHROOT_DIR}" | cut -f1 > "${ISO_DIR}/casper/filesystem.size"
    
    # Create filesystem.manifest
    chroot "${CHROOT_DIR}" dpkg-query -W --showformat='${Package} ${Version}\n' \
        > "${ISO_DIR}/casper/filesystem.manifest" 2>/dev/null || true
    
    log_info "Squashfs created"
}

#===============================================================================
# Setup bootloader
#===============================================================================
setup_bootloader() {
    log_info "Setting up bootloader..."
    
    # Copy kernel and initrd
    cp "${CHROOT_DIR}"/boot/vmlinuz-* "${ISO_DIR}/casper/vmlinuz"
    cp "${CHROOT_DIR}"/boot/initrd.img-* "${ISO_DIR}/casper/initrd"
    
    # Create GRUB configuration
    mkdir -p "${ISO_DIR}/boot/grub"
    cat > "${ISO_DIR}/boot/grub/grub.cfg" << 'EOF'
set timeout=10
set default=0

menuentry "PandaOS - Start" {
    linux /casper/vmlinuz boot=casper quiet splash loglevel=3 ---
    initrd /casper/initrd
}

menuentry "PandaOS - Safe Mode" {
    linux /casper/vmlinuz boot=casper nomodeset quiet splash loglevel=3 ---
    initrd /casper/initrd
}

menuentry "PandaOS - Install" {
    linux /casper/vmlinuz boot=casper only-ubiquity quiet splash loglevel=3 ---
    initrd /casper/initrd
}
EOF
    
    # Create disk info
    echo "PandaOS ${DISTRO_VERSION} \"${DISTRO_CODENAME}\" - Release amd64" > "${ISO_DIR}/.disk/info"
    touch "${ISO_DIR}/.disk/base_installable"
    echo "full_cd/single" > "${ISO_DIR}/.disk/cd_type"
    
    log_info "Bootloader configured"
}

#===============================================================================
# Generate ISO
#===============================================================================
generate_iso() {
    log_info "Generating ISO image..."
    
    # Create UEFI boot image
    grub-mkstandalone \
        --format=x86_64-efi \
        --output="${ISO_DIR}/boot/grub/efi.img" \
        --locales="" \
        --fonts="" \
        "boot/grub/grub.cfg=${ISO_DIR}/boot/grub/grub.cfg"
    
    # Create FAT16 EFI partition
    dd if=/dev/zero of="${ISO_DIR}/boot/grub/efi.img" bs=1M count=4 2>/dev/null
    mkfs.vfat "${ISO_DIR}/boot/grub/efi.img"
    
    mkdir -p /tmp/efi_mount
    mount "${ISO_DIR}/boot/grub/efi.img" /tmp/efi_mount
    mkdir -p /tmp/efi_mount/EFI/BOOT
    grub-mkstandalone \
        --format=x86_64-efi \
        --output=/tmp/efi_mount/EFI/BOOT/BOOTX64.EFI \
        --locales="" \
        --fonts="" \
        "boot/grub/grub.cfg=${ISO_DIR}/boot/grub/grub.cfg"
    umount /tmp/efi_mount
    
    # Create BIOS boot image
    grub-mkstandalone \
        --format=i386-pc \
        --output="${ISO_DIR}/boot/grub/bios.img" \
        --install-modules="linux normal iso9660 biosdisk memdisk search tar ls" \
        --modules="linux normal iso9660 biosdisk search" \
        --locales="" \
        --fonts="" \
        "boot/grub/grub.cfg=${ISO_DIR}/boot/grub/grub.cfg"
    
    # Create hybrid ISO
    xorriso -as mkisofs \
        -iso-level 3 \
        -full-iso9660-filenames \
        -volid "PANDAOS" \
        -eltorito-boot boot/grub/bios.img \
        -no-emul-boot \
        -boot-load-size 4 \
        -boot-info-table \
        --eltorito-catalog boot/grub/boot.cat \
        --grub2-boot-info \
        --grub2-mbr /usr/lib/grub/i386-pc/boot_hybrid.img \
        -eltorito-alt-boot \
        -e boot/grub/efi.img \
        -no-emul-boot \
        -append_partition 2 0xef "${ISO_DIR}/boot/grub/efi.img" \
        -output "${ISO_NAME}" \
        -graft-points \
        "${ISO_DIR}" \
        /boot/grub/bios.img="${ISO_DIR}/boot/grub/bios.img"
    
    log_info "ISO generated: ${ISO_NAME}"
}

#===============================================================================
# Main build process
#===============================================================================
main() {
    log_info "=========================================="
    log_info "PandaOS Build System"
    log_info "Version: ${DISTRO_VERSION}"
    log_info "=========================================="
    
    check_requirements
    setup_build_env
    bootstrap_base
    configure_repositories
    install_packages
    run_customization_scripts
    apply_branding
    install_themes
    configure_plymouth
    configure_sddm
    setup_dock
    cleanup_chroot
    create_squashfs
    setup_bootloader
    generate_iso
    
    log_info "=========================================="
    log_info "Build complete!"
    log_info "ISO: $(pwd)/${ISO_NAME}"
    log_info "=========================================="
}

# Run main
main "$@"
