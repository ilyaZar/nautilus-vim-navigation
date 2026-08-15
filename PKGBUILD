# Maintainer: Fabian Bornschein <fabiscafe@archlinux.org>
# Maintainer: Jan Alexander Steffens (heftig) <heftig@archlinux.org>
# Contributor: Jan de Groot <jgc@archlinux.org>

pkgbase=nautilus
pkgname=(
  nautilus
  libnautilus-extension
  libnautilus-extension-docs
)
pkgver=50.2.2
pkgrel=1.1
pkgdesc="Default file manager for GNOME"
url="https://apps.gnome.org/Nautilus/"
arch=(x86_64)
license=(GPL-3.0-or-later)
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
  gi-docgen
  git
  glib2-devel
  gobject-introspection
  meson
)
checkdepends=(
  python-gobject
  weston
)
source=(
  "git+https://gitlab.gnome.org/GNOME/nautilus.git#tag=${pkgver/[a-z]/.&}"
  nautilus-vim-navigation.patch
)
b2sums=(
  'c748bfc248eea9ca9ee7fa4f61393fc551d0591fa3da3eca2ce507eb0b5bcfa0a72dacd4826f3b3e363f9fa11ccd14d73f73f51e4f9aae54461a0728236573df'
  '7cd545307c7e7c690edc9b9d879fab42128cbc6fc939410fa860a354c1f696e54be88e57dcbb7efb70a3ae68b1806b5940862ca365d960d61654eed0169c086f'
)
validpgpkeys=(
  6B211753AC950672287226800538577822AE4B17
  550660707A6F40376B9B9F8D504A78811E6160CC
)

prepare() {
  cd nautilus
  git apply --check "$srcdir/nautilus-vim-navigation.patch"
  git apply "$srcdir/nautilus-vim-navigation.patch"
}

build() {
  local meson_options=(
    -D docs=true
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

_pick() {
  local p="$1" f d
  shift
  for f; do
    d="$srcdir/$p/${f#$pkgdir/}"
    mkdir -p "$(dirname "$d")"
    mv "$f" "$d"
    rmdir -p --ignore-fail-on-non-empty "$(dirname "$f")"
  done
}

package_nautilus() {
  depends+=(libnautilus-extension.so)
  groups=(gnome)
  provides=(nautilus-vim-navigation)

  meson install -C build --destdir "$pkgdir"

  cd "$pkgdir"

  _pick libne usr/include
  _pick libne usr/lib/{girepository-1.0,libnautilus-extension*,pkgconfig}
  _pick libne usr/share/gir-1.0

  _pick ldocs usr/share/doc

  install -Dm644 "$srcdir/nautilus-vim-navigation.patch" \
    "$pkgdir/usr/share/doc/nautilus/nautilus-vim-navigation.patch"
}

package_libnautilus-extension() {
  pkgdesc="Extension interface for Nautilus"
  depends=(
    glib2
    glibc
    libgcc
  )
  provides=(libnautilus-extension.so)

  mv libne/* "$pkgdir"
}

package_libnautilus-extension-docs() {
  pkgdesc="Extension interface for Nautilus (documentation)"
  depends=()

  mv ldocs/* "$pkgdir"
}

# vim:set sw=2 sts=-1 et:
