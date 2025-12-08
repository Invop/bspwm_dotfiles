#!/bin/bash


PACMAN_PACKAGE_FILE="resources/pacman-packages"
AUR_PACKAGE_FILE="resources/aur-packages"
DEV_PACKAGE_FILE="resources/dev-packages"

# Colors
GREEN="\e[32m"
YELLOW="\e[33m"
CYAN="\e[36m"
RESET="\e[0m"


log_success() {
    echo -e "${GREEN}[+] $1${RESET}"
}

log_info() {
    echo -e "${CYAN}[*] $1${RESET}"
}

ask() {
    read -rp "$1 [Y/n]: " answer
    [[ "$answer" =~ ^[Nn]$ ]] && return 1
    return 0
}

file_check() {
    if [[ ! -f "$1" ]]; then
        echo "Error: Required file '$1' not found!"
        exit 1
    fi
}

# Check package lists exist
file_check "$PACMAN_PACKAGE_FILE"
file_check "$AUR_PACKAGE_FILE"
file_check "$DEV_PACKAGE_FILE"

install_packages() {
    local file="$1"
    local installer="$2"       # pacman or yay
    local name="$3"            # label for logging

    file_check "$file"

    log_info "Installing $name packages..."

    while IFS= read -r pkg; do
        # Skip blank or commented-out lines
        [[ -z "$pkg" || "$pkg" =~ ^# ]] && continue

        # Select correct command
        if [[ "$installer" == "pacman" ]]; then
            sudo pacman -S --noconfirm --needed  "$pkg"
        else
            yay -S --noconfirm --needed  "$pkg"
        fi

        log_success "Installed $name: $pkg"
    done < "$file"
}

# Wrappers for cleaner calls
install_pacman_packages() {
    install_packages "$PACMAN_PACKAGE_FILE" "pacman" "Pacman"
}

install_aur_packages() {
    install_packages "$AUR_PACKAGE_FILE" "yay" "AUR"
}

install_dev_packages() {
    install_packages "$DEV_PACKAGE_FILE" "pacman" "Dev"
}





log_info "Starting system setup..."
if ask "1) Update system packages (pacman -Syu)?"; then
    log_success "Updating system..."
    sudo pacman -Syu
fi

if ask "2) Install required packages (pacman + AUR)?"; then
    install_pacman_packages
    install_aur_packages
fi

if ask "3) Install developer tools and libraries?"; then
    install_dev_packages
fi
log_success "Setup complete!"

