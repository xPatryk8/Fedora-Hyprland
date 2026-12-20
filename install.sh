#!/usr/bin/env bash
set -eou pipefail

source ./scripts/log.sh
source ./scripts/packages.sh
source ./scripts/dotfiles.sh
source ./scripts/fonts.sh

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
  install_fonts
  install_hyprland
  install_flatpak_packages
  install_appimages
  copy_dotfiles
}


show_menu() {
  local choice selected action

  while true; do
    clear
    tput civis

    echo
    echo " ===================================================="
    echo
    echo "       Fedora + Hyprland Minimal Setup"
    echo
    echo " ===================================================="

    for i in "${!OPTIONS[@]}"; do
      printf "  [%d] %s\n" \
        "$((i + 1))" \
        "${OPTIONS[$i]%%:*}"
    done

    echo "  [0] Exit"
    echo " ===================================================="
    echo

    tput cnorm
    read -rp "  Option: " choice

    if [[ "$choice" == "0" ]]; then
      clear
      log INFO "Exiting installer..."
      break
    fi

    if [[ ! "$choice" =~ ^[0-9]+$ ]] ||
       (( choice < 1 || choice > ${#OPTIONS[@]} )); then
      log WARNING "Invalid option!"
      sleep 1
      continue
    fi

    selected="${OPTIONS[$((choice - 1))]}"
    action="${selected#*:}"

    clear
    log INFO "Running ${selected%%:*}..."
    echo

    if "$action"; then
      log INFO "Operation completed."
    else
      log ERROR "Operation failed!"
    fi

    echo
    read -rp "Press Enter to return to menu..."
  done

  tput cnorm
}

show_menu

