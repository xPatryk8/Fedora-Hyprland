#!/usr/bin/env bash
set -eou pipefail

source ./scripts/log.sh
source ./scripts/packages.sh
source ./scripts/dotfiles.sh

DNF_DIR="./packages/dnf_packages.txt"
FLATPAK_DIR="./packages/flatpak_packages.txt"
APPIMAGES_DIR="./packages/appimages.txt"

DOTFILES_REPO="https://github.com/xPatryk8/dotfiles"
DOTFILES_DIR="$HOME/.dotfiles"
BACKUP_DIR="${DOTFILES_DIR}_backup"

check_dependencies() {
  local dependencies=(
    git
    wget
    flatpak
    stow
    dnf
  )

  local missing=()

  for cmd in "${dependencies[@]}"; do
    if ! command -v "$cmd" &>/dev/null; then
      missing+=("$cmd")
    fi
  done

  if (( ${#missing[@]} > 0 )); then
    log ERROR "Missing dependencies: ${missing[*]}"
    return 1
  fi
}

check_dependencies

OPTIONS=(
  "Run full installation:full_install"
  "Install only Hyprland:install_hyprland"
  "Install only DNF packages:install_DNF_packages"
  "Install only Flatpak packages:install_flatpak_packages"
  "Install only AppImages:install_appimages"
  "Copy dotfiles:copy_dotfiles"
)

echo "Welcome to Fedora Minimal installer!"

install_hyprland () {
  sudo -v
  log INFO "Enabling lionheartp/Hyprland..."
  sudo dnf copr enable -y lionheartp/Hyprland

  log INFO "Installing Hyprland"
  sudo dnf install -y Hyprland
}

full_install () {
  local answer
  read -r -p "Start full installation? " answer
  if [[ ! "$answer" =~ ^[Yy]$ ]]; then
    log INFO "Installation canceled."
    return 0
  fi

  install_DNF_packages
  install_hyprland
  install_flatpak_packages
  install_appimages
  copy_dotfiles
}

for i in "${!OPTIONS[@]}"; do
    echo "[$((i+1))] ${OPTIONS[$i]%%:*}"
done

read -rp "Option: " choice

if [[ "$choice" =~ ^[0-9]+$ ]] && 
   (( choice >= 1 && choice <= ${#OPTIONS[@]} )); then

    selected="${OPTIONS[$((choice-1))]}"
    action="${selected#*:}"

    log INFO "Running ${selected%%:*}..."
    "$action"

else
    log ERROR "Invalid option!"
    exit 1
fi
