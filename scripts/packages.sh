#!/usr/bin/env bash
set -eou pipefail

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

install_YTM_Desktop () {
  local link="https://github.com/ytmdesktop/ytmdesktop/releases/latest/download/youtube-music-desktop-app-2.1.0-1.x86_64.rpm"
  local file="$(mktemp)"
  
  log INFO "Dowloading YTM Desktop RPM..."
  if ! wget -qO "$file" "$link"; then
    rm -f "$file"
    log ERROR "Failed to download YTM Desktop RPM."
    return 1
  fi

  log INFO "Installing YTM Desktop RPM..."
  sudo dnf install -y "$file"

  rm -f "$file"
}

install_OTD () {
  local link-"https://github.com/OpenTabletDriver/OpenTabletDriver/releases/latest/download/opentabletdriver-0.6.8.1-1.x86_64.rpm"
  local file="$(mktemp)"

  log INFO "Dowloading OpenTabletDriver RPM..."
  if ! wget -qO "$file" "$link"; then
    rm -f "$file"
    log ERROR "Failed to download OpenTabletDriver RPM."
    return 1
  fi

  log INFO "Installing YTM Desktop RPM..."
  sudo dnf install -y "$file"

  rm -f "$file"
}

install_DNF_packages () {
  sudo -v

  local packages=()
  read_packages "$DNF_DIR" packages

  log INFO "Enabling lihaohong/yazi..."
  dnf copr enable lihaohong/yazi

  log INFO "Updating DNF packages..."
  sudo dnf update -y

  if (( ${#packages[@]} == 0 )); then
    log WARN "No DNF packages to install."
    return 0
  fi

  log INFO "Installing DNF packages..."
  sudo dnf install -y "${packages[@]}"

  install_YTM_Desktop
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

