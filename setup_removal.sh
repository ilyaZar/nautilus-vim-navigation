#!/bin/bash

set -euo pipefail

CUSTOM_PACKAGE="nautilus-vim-navigation"
MARKER="/usr/share/doc/$CUSTOM_PACKAGE/nautilus-vim-navigation.patch"

GREEN='\033[0;32m'
RED='\033[0;31m'
CYAN='\033[0;36m'
NC='\033[0m'

ok() {
  echo -e "${GREEN}[ok]${NC} $1"
}

error() {
  echo -e "${RED}[error]${NC} $1" >&2
}

info() {
  echo -e "${CYAN}[info]${NC} $1"
}

install_remove() {
  local installed_version
  local repository_version

  if ! command -v pacman >/dev/null 2>&1; then
    error "pacman is unavailable"
    return 1
  fi

  if ! pacman -Q "$CUSTOM_PACKAGE" >/dev/null 2>&1; then
    ok "Official Nautilus is already in use"
    return 0
  fi

  installed_version="$(pacman -Q "$CUSTOM_PACKAGE" 2>/dev/null | awk '{print $2}')"
  repository_version="$(
    LC_ALL=C pacman -Si nautilus 2>/dev/null |
      awk '$1 == "Version" { print $3; exit }'
  )"

  info "Replacing custom Nautilus $installed_version with official $repository_version"
  sudo pacman -S --noconfirm --ask=4 nautilus

  installed_version="$(pacman -Q nautilus 2>/dev/null | awk '{print $2}')"
  if pacman -Q "$CUSTOM_PACKAGE" >/dev/null 2>&1 ||
     [[ "$installed_version" != "$repository_version" || -e "$MARKER" ]]; then
    error "Official Nautilus restoration could not be verified"
    return 1
  fi

  ok "Restored official Nautilus $installed_version"
  info "User files and Nautilus preferences were preserved"
  info "Close and reopen Nautilus to load the official executable"
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
  install_remove "$@"
fi
