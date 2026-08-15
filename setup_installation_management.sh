#!/bin/bash

set -euo pipefail

NAUTILUS_SETUP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
NAUTILUS_SETUP_PACKAGE="nautilus-vim-navigation"
NAUTILUS_SETUP_VERSION="50.2.2-1"
NAUTILUS_SETUP_MARKER="/usr/share/doc/$NAUTILUS_SETUP_PACKAGE/nautilus-vim-navigation.patch"

install_verify() {
  local installed_version

  command -v pacman >/dev/null 2>&1 || return 1
  installed_version="$(pacman -Q "$NAUTILUS_SETUP_PACKAGE" 2>/dev/null | awk '{print $2}')"

  [[ "$installed_version" == "$NAUTILUS_SETUP_VERSION" ]] &&
    [[ -x /usr/bin/nautilus ]] &&
    [[ -r "$NAUTILUS_SETUP_MARKER" ]] &&
    cmp -s \
      "$NAUTILUS_SETUP_DIR/nautilus-vim-navigation.patch" \
      "$NAUTILUS_SETUP_MARKER"
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
  if install_verify; then
    exit 0
  fi
  exit 1
fi
