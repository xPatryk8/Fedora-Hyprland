#!/usr/bin/env bash
set -eou pipefail

copy_dotfiles() {
  log INFO "Initializing and applying dotfiles with chezmoi..."
  chezmoi init --apply "$DOTFILES_REPO"
}
