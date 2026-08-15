# Maintainer: Ilya Zarubin <36898027+ilyaZar at users dot noreply dot github dot com>

pkgname=nautilus-vim-navigation
pkgver=50.2.2
pkgrel=1
pkgdesc="GNOME Files with Vim-style navigation for Vim, Neovim, and nvim users"
url="https://github.com/ilyaZar/nautilus-vim-navigation"
arch=(x86_64)
license=(GPL-3.0-or-later)
groups=(gnome)
depends=(
  cairo
  dconf
  gdk-pixbuf2
  gexiv2
  glib2
  glibc
  glycin
  glycin-gtk4
  gnome-autoar
  gnome-desktop-4
  graphene
  gst-plugins-base-libs
  gstreamer
  gtk4
  gvfs
  hicolor-icon-theme
  icu
  libadwaita
  libcloudproviders
  libgcc
  libnautilus-extension.so
  libportal
  libportal-gtk4
  libx11
  localsearch
  pango
  tinysparql
  wayland
  xdg-user-dirs-gtk
)
makedepends=(
  appstream
  blueprint-compiler
  git
  glib2-devel
  gobject-introspection
  meson
)
checkdepends=(
  python-gobject
  weston
)
provides=("nautilus=$pkgver")
conflicts=(nautilus)
source=(
  "git+https://gitlab.gnome.org/GNOME/nautilus.git#tag=${pkgver/[a-z]/.&}"
  nautilus-vim-navigation.patch
)
b2sums=(
  'c748bfc248eea9ca9ee7fa4f61393fc551d0591fa3da3eca2ce507eb0b5bcfa0a72dacd4826f3b3e363f9fa11ccd14d73f73f51e4f9aae54461a0728236573df'
  '1952e083fc464038a4591205a38ace4ff7e6b62967da3d30ace694b2b88dc6721dc38d2771515b6a7b831576ac6e8ae8193c7cfd2f164d4985dbdb63012ae1a9'
)

prepare() {
  cd nautilus
  git apply --check "$srcdir/nautilus-vim-navigation.patch"
  git apply "$srcdir/nautilus-vim-navigation.patch"
}

build() {
  local meson_options=(
    -D docs=false
    -D packagekit=false
    -D selinux=false
  )

  arch-meson nautilus build "${meson_options[@]}"
  meson compile -C build
}

check() (
  export XDG_RUNTIME_DIR="$PWD/runtime-dir"
  mkdir -p -m 700 "$XDG_RUNTIME_DIR"

  export WAYLAND_DISPLAY="wl-$pkgname-$RANDOM"
  weston --backend=headless --socket="$WAYLAND_DISPLAY" --idle-time=0 &
  _w=$!

  trap "kill $_w; wait" EXIT

  export NO_AT_BRIDGE=1 GTK_A11Y=none
  export GIO_USE_VFS=local
  meson test -C build --print-errorlogs
)

package() {
  meson install -C build --destdir "$pkgdir"

  rm -r "$pkgdir/usr/include/nautilus"
  rmdir "$pkgdir/usr/include"
  rm -r "$pkgdir/usr/lib/girepository-1.0"
  rm -f "$pkgdir/usr/lib/libnautilus-extension.so"*
  rm -r "$pkgdir/usr/lib/pkgconfig"
  rm -r "$pkgdir/usr/share/gir-1.0"

  install -Dm644 "$srcdir/nautilus-vim-navigation.patch" \
    "$pkgdir/usr/share/doc/$pkgname/nautilus-vim-navigation.patch"
}

# vim:set sw=2 sts=-1 et:
