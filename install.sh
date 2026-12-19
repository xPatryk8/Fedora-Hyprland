#!/usr/bin/env bash
set -eou pipefail

sudo -v

source ./scripts/log.sh

OPTIONS=(
  "Run full installation:full_install"
  "Install only Hyprland:install_hyprland"
  "Copy dotfiles:copy_dotfiles"
  "Install only DNF packages:install_DNF_packages"
)

echo "Welcome to Fedora Minimal installer!"

install_DNF_packages () {
  local packages=(git stow neovim fastfetch kitty)

  log INFO "Updating DNF packages..."
  sudo dnf update -y

  log INFO "Installing DNF packages..."
  sudo dnf install -y "${packages[@]}"
}

install_hyprland () {
  log INFO "Enabling lionheartp/Hyprland..."
  sudo dnf copr enable lionheartp/Hyprland

  log INFO "Installing Hyprland"
  sudo dnf in Hyprland
}

copy_dotfiles () {
  local DOTFILES_REPO="https://github.com/xPatryk8/dotfiles"
  local DOTFILES_DIR="$HOME/.dotfiles"
  local BACKUP_DIR="${DOTFILES_DIR}_backup"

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

  read -r -p "Apply these links? [y/n]: " backup
  case "$BACKUP" in
    y|Y) stow --dir="$DOTFILES_DIR" --target="$HOME" .config ;;
    n|N) echo "Clone kept; Stow changes not applied." ;;
    *) echo "Answer y or n."; return 0 ;;
  esac
}

full_install () {
  log INFO "Running full instalation..."
  install_DNF_packages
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
