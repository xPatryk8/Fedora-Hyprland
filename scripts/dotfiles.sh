#!/usr/bin/env bash
set -eou pipefail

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
  stow --dir="$(dirname "$DOTFILES_DIR")" --target="$HOME" \
       --simulate --verbose "$(basename "$DOTFILES_DIR")"

  read -r -p "Apply changes? [y/n]: " answer

  if [[ "$answer" =~ ^[Yy]$ ]]; then
    stow --dir="$(dirname "$DOTFILES_DIR")" --target="$HOME" \
         --verbose "$(basename "$DOTFILES_DIR")"
  else
    log INFO "Stow changes not applied."
  fi
}
