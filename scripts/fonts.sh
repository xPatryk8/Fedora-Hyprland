#!/usr/bin/env bash
set -eou pipefail

install_Iosevka () {
  local link="https://github.com/be5invis/Iosevka/releases/latest/download/PkgTTC-SGr-IosevkaTerm-34.9.2.zip"
  local font_dir="$HOME/.local/share/fonts/Iosevka"
  local tmp_dir="$(mktemp -d)"

  log INFO "Dowloading Iosevka font..."
  if ! wget -qO "$tmp_dir/iosevka.zip" "$link"; then
    rm -f "$tmp_dir"
    log ERROR "Failed to download Iosevka font."
    return 1
  fi

  log INFO "Extracting Iosevka..."
  if ! unzip -q "$tmp_dir/iosevka.zip" -d "$tmp_dir/fonts"; then
    rm -rf "$tmp_dir"
    log ERROR "Failed to extract Iosevka font."
    return 1
  fi

  log INFO "Installing Iosevka..."

  mkdir -p "$font_dir"

  if ! find "$tmp_dir/fonts" -type f -iname "*.ttc" \
      -exec cp -f {} "$font_dir/" \; ; then
    rm -rf "$tmp_dir"
    log ERROR "Failed to install Iosevka font."
    return 1
  fi

  fc-cache -f "$font_dir"

  rm -rf "$tmp_dir"
}

install_fonts () {
  install_Iosevka
}
