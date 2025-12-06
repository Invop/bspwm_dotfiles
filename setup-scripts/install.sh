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
            sudo pacman -S --noconfirm "$pkg"
        else
            yay -S --noconfirm "$pkg"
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


create_default_directories() {
    log_success "Creating default folders..."
    mkdir -p $HOME/.config
    mkdir -p $HOME/Videos $HOME/Documents $HOME/Downloads $HOME/Music
}


log_info "Starting system setup..."

# 1) Dotfiles
if ask "1) Install all dotfiles?"; then
    create_default_directories
fi

# 2) Update Arch system
if ask "2) Update Arch database (pacman -Syu)?"; then
    log_success "Updating system..."
    sudo pacman -Syu
fi

# 3) BSPWM dependencies
if ask "3) Install BSPWM dependencies (pacman + AUR)?"; then
    install_pacman_packages
    install_aur_packages
fi

# 4) Dev dependencies
if ask "4) Install developer dependencies?"; then
    install_dev_packages
fi

log_success "Setup complete!"
