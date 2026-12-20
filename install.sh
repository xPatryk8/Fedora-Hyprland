#!/usr/bin/env bash
set -eou pipefail

source ./scripts/log.sh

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

read_packages () {
  local file="$1"
  local -n result="$2"

  if [[ ! -f "$file" ]]; then
    log ERROR "Package list not found: $file"
    return 1
  fi

  result=()

  while IFS= read -r package || [[ -n "$package" ]]; do
    [[ "$package" =~ ^[[:space:]]*(#|$) ]] && continue
    result+=("$package")
  done < "$file"
}

install_DNF_packages () {
  sudo -v

  local packages=()
  read_packages "$DNF_DIR" packages

  log INFO "Updating DNF packages..."
  sudo dnf update -y

  if (( ${#packages[@]} == 0 )); then
    log WARN "No DNF packages to install."
    return 0
  fi

  log INFO "Installing DNF packages..."
  sudo dnf install -y "${packages[@]}"
}

install_hyprland () {
  sudo -v
  log INFO "Enabling lionheartp/Hyprland..."
  sudo dnf copr enable -y lionheartp/Hyprland

  log INFO "Installing Hyprland"
  sudo dnf install -y Hyprland
}

install_flatpak_packages () {
  local packages=()
  read_packages "$FLATPAK_DIR" packages

  if (( ${#packages[@]} == 0 )); then
    log WARN "No Flatpak packages to install."
    return 0
  fi

  log INFO "Installing flatpak packages..."
  flatpak install -y flathub "${packages[@]}"
}

install_appimages () {
  local packages=()
  local installer

  read_packages "$APPIMAGES_DIR" packages

  if (( ${#packages[@]} == 0 )); then
    log WARN "No AppImages to install."
    return 0
  fi

  log INFO "Installing AM..."

  installer="$(mktemp)"
  if ! wget  -O "$installer" \
    https://raw.githubusercontent.com/ivan-hc/AM/main/AM-INSTALLER; then
    rm -f "$instaler"
    log ERROR "Failed to download AM installer."
    return 1
  fi

  chmod +x "$installer"

  if ! "$installer" -i am; then
    rm -f "$installer"
    log ERROR "Failed to install AM."
    return 1

  fi

  "$installer" -i am
  rm "$installer"

  log INFO "Installing AppImages..."
  am -i --user "${packages[@]}"
}

copy_dotfiles () {
  local backup
  
  if [[ -e "$DOTFILES_DIR" ]]; then
    echo "Dotfiles path already exists: $DOTFILES_DIR"
    read -r -p "Move it to a backup before cloning? [y/n]: " backup

    case "$backup" in
      y|Y)
        if [[ -e "$BACKUP_DIR" ]]; then
          log ERROR "Backup path already exists: $BACKUP_DIR" >&2
          return 1
        fi

        log INFO "Creating backup at $BACKUP_DIR..."
        mv -- "$DOTFILES_DIR" "$BACKUP_DIR" || return 1 ;;
      n|N)
        local answer
        read -r -p "Remove $DOTFILES_DIR ? " answer
        if [[ ! "$answer" =~ ^[Yy]$ ]]; then
          log INFO "Copying dotfiles canceled"
          return 0
        fi
        log INFO "Removing $DOTFILES_DIR"
        rm -rf "$DOTFILES_DIR" ;;
      *)
        echo "Answer y or n."
        return 0 ;;
    esac
  fi

  log INFO "Cloning dotfiles..."
  git clone "$DOTFILES_REPO" "$DOTFILES_DIR"

  log INFO "Previewing Stow changes..."
  stow --dir="$DOTFILES_DIR" --target="$HOME" --simulate --verbose .config

  read -r -p "Apply changes? [y/n]: " answer

  if [[ "$answer" =~ ^[Yy]$ ]]; then
      stow --dir="$DOTFILES_DIR" --target="$HOME" .config
  else
      log INFO "Stow changes not applied."
  fi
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
