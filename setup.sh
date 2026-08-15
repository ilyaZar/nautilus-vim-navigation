#!/bin/bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
UPSTREAM_VERSION="50.2.2-1"
PACKAGE_NAME="nautilus-vim-navigation"
CUSTOM_VERSION="50.2.2-1"
CACHE_ROOT="${XDG_CACHE_HOME:-$HOME/.cache}/nautilus-setup"
PACKAGE_CACHE="$CACHE_ROOT/packages"
BUILD_DIR=""

GREEN='\033[0;32m'
YELLOW='\033[0;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
NC='\033[0m'

ok() {
  echo -e "${GREEN}[ok]${NC} $1"
}

warn() {
  echo -e "${YELLOW}[warn]${NC} $1" >&2
}

error() {
  echo -e "${RED}[error]${NC} $1" >&2
}

info() {
  echo -e "${CYAN}[info]${NC} $1"
}

cleanup() {
  if [[ -n "$BUILD_DIR" && -d "$BUILD_DIR" &&
        "$BUILD_DIR" == "$CACHE_ROOT"/build.* ]]; then
    rm -rf -- "$BUILD_DIR"
  fi
}

require_command() {
  local command_name="$1"

  if ! command -v "$command_name" >/dev/null 2>&1; then
    error "Missing required command: $command_name"
    exit 1
  fi
}

repository_version() {
  LC_ALL=C pacman -Si nautilus 2>/dev/null |
    awk '$1 == "Version" { print $3; exit }'
}

source "$SCRIPT_DIR/setup_installation_management.sh"
trap cleanup EXIT

printf '\n%b=== Nautilus Vim Navigation Setup ===%b\n' "$CYAN" "$NC"
printf 'Source:   %s\n' "$SCRIPT_DIR"
printf 'Baseline: nautilus %s\n' "$UPSTREAM_VERSION"
printf 'Package:  %s %s\n\n' "$PACKAGE_NAME" "$CUSTOM_VERSION"

if [[ "$EUID" -eq 0 ]]; then
  error "Run this setup as the regular desktop user"
  exit 1
fi

for command_name in awk bsdtar cmp find git grep install makepkg pacman sudo; do
  require_command "$command_name"
done

repo_version="$(repository_version)"
if [[ "$repo_version" != "$UPSTREAM_VERSION" ]]; then
  error "Arch provides nautilus $repo_version, but this patch targets $UPSTREAM_VERSION"
  error "Update PKGBUILD, the patch, and recorded versions before rebuilding"
  exit 1
fi

if install_verify; then
  ok "Nautilus Vim navigation is already installed"
  exit 0
fi

info "Installing official Arch build and test dependencies"
sudo pacman -S --needed --noconfirm \
  base-devel \
  appstream \
  blueprint-compiler \
  git \
  glib2-devel \
  gobject-introspection \
  meson \
  python-gobject \
  weston

mkdir -p "$CACHE_ROOT" "$PACKAGE_CACHE"
BUILD_DIR="$(mktemp -d "$CACHE_ROOT/build.XXXXXX")"
install -m 0644 "$SCRIPT_DIR/PKGBUILD" "$BUILD_DIR/PKGBUILD"
install -m 0644 \
  "$SCRIPT_DIR/nautilus-vim-navigation.patch" \
  "$BUILD_DIR/nautilus-vim-navigation.patch"

info "Building the patched package and running the upstream test suite"
(
  cd "$BUILD_DIR"
  makepkg --cleanbuild --noconfirm
)

mapfile -t package_candidates < <(
  find "$BUILD_DIR" -maxdepth 1 -type f \
    -name "$PACKAGE_NAME-$CUSTOM_VERSION-x86_64.pkg.tar.*" -print
)
if [[ "${#package_candidates[@]}" -ne 1 ]]; then
  error "Expected exactly one Nautilus package, found ${#package_candidates[@]}"
  exit 1
fi
package_path="${package_candidates[0]}"

if ! bsdtar -xOf "$package_path" .PKGINFO |
     grep -Fxq "pkgname = $PACKAGE_NAME"; then
  error "Built package name does not match $PACKAGE_NAME"
  exit 1
fi
if ! bsdtar -xOf "$package_path" .PKGINFO |
     grep -Fxq "pkgver = $CUSTOM_VERSION"; then
  error "Built package metadata does not match $CUSTOM_VERSION"
  exit 1
fi
if ! bsdtar -tf "$package_path" |
     grep -Fxq "usr/share/doc/$PACKAGE_NAME/nautilus-vim-navigation.patch"; then
  error "Built package does not contain the patch marker"
  exit 1
fi

cached_package="$PACKAGE_CACHE/$(basename "$package_path")"
install -m 0644 "$package_path" "$cached_package"

info "Installing the patched Nautilus package"
sudo pacman -U --noconfirm --ask=4 "$cached_package"

if ! install_verify; then
  error "Installed package did not pass verification"
  exit 1
fi

ok "Installed $PACKAGE_NAME $CUSTOM_VERSION"
warn "Close and reopen Nautilus to load the new executable"
info "User files and Nautilus preferences were left untouched"
