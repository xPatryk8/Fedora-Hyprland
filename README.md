# Fedora + Hyprland

A simple installation script for setting up Hyprland on a fresh Fedora installation.

## Installation

1. Clone the repository:

``` bash
git clone https://github.com/xPatryk8/Fedora-Hyprland.git
cd Fedora-Hyprland
```

2. Edit the package lists in packages/ to choose which applications you want to install.
3. Run the installer:
```bash
chmod +x ./install.sh
./install.sh
```

## Requirements
- Fresh Fedora installation (tested on Fedora Everything installer)
- Git
- Internet connection
- wget
- flatpak
- stow


## Features
- Hyprland setup
- Package installation via DNF, Flatpak and AppImages
- Personal dotfiles for the programs I use

The installer creates its own .dotfiles directory for configuration files.
