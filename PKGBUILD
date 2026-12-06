# Maintainer: Ruslan <ruslan@example.com>
# SPDX-License-Identifier: GPL-2.0-or-later

pkgname=plasma-keyboard-full
pkgver=6.8.80.r550.g2e9c843
pkgrel=1
pkgdesc="KDE Plasma virtual keyboard with full desktop key support (Fn, arrows, Ctrl, F1-F12)"
arch=('x86_64' 'aarch64')
url="https://invent.kde.org/plasma/plasma-keyboard"
license=('GPL-2.0-or-later' 'LGPL-2.1-or-later')
depends=(
    'qt6-base'
    'qt6-declarative'
    'qt6-multimedia'
    'qt6-wayland'
    'kcoreaddons'
    'ki18n'
    'kcmutils'
    'kpackage'
    'kconfig'
    'kcrash'
    'kemoji'
    'libxkbcommon'
    'plasma-workspace'
)
makedepends=(
    'cmake'
    'extra-cmake-modules'
    'pkgconf'
    'wayland-protocols'
    'plasma-wayland-protocols'
    'qt6-wayland'
    'git'
    'ninja'
)
optdepends=(
    'libpinyin: Chinese Pinyin input support'
    'libchewing: Chinese Zhuyin (Chewing) input support'
    'libhangul: Korean input support'
    'anthy-unicode: Japanese input support (preferred)'
    'anthy: Japanese input support (fallback)'
)
provides=('plasma-keyboard')
conflicts=('plasma-keyboard' 'plasma-keyboard-git')
source=()
sha256sums=()

pkgver() {
    cd "$startdir"
    local ver
    ver=$(grep -m1 'set(PROJECT_VERSION' CMakeLists.txt | sed 's/.*"\(.*\)".*/\1/')
    printf "%s.r%s.g%s" "$ver" "$(git rev-list --count HEAD)" "$(git rev-parse --short HEAD)"
}

prepare() {
    cd "$startdir"
    # Adjust PROJECT_DEP_VERSION to match installed libplasma / plasma-workspace version
    local installed_pq
    installed_pq=$(pacman -Q libplasma 2>/dev/null | awk '{print $2}' | cut -d'-' -f1)
    if [[ -z "$installed_pq" ]]; then
        installed_pq=$(grep -oP 'set\(PACKAGE_VERSION "\K[^"]+' /usr/lib/cmake/PlasmaQuick/PlasmaQuickConfigVersion.cmake 2>/dev/null || true)
    fi
    if [[ -n "$installed_pq" ]]; then
        sed -i "s/set(PROJECT_DEP_VERSION \"[^\"]*\")/set(PROJECT_DEP_VERSION \"${installed_pq}\")/" CMakeLists.txt
        echo "Patched PROJECT_DEP_VERSION to installed Plasma version: ${installed_pq}"
    else
        sed -i 's/find_package(PlasmaQuick ${PROJECT_DEP_VERSION} REQUIRED)/find_package(PlasmaQuick REQUIRED)/' CMakeLists.txt
        echo "Patched PlasmaQuick requirement to unversioned"
    fi
}

build() {
    local enable_libpinyin=OFF
    local enable_libchewing=OFF
    local enable_libhangul=OFF
    local enable_anthy=OFF

    pkg-config --exists libpinyin && enable_libpinyin=ON
    pkg-config --exists chewing && enable_libchewing=ON
    pkg-config --exists libhangul && enable_libhangul=ON
    (pkg-config --exists anthy-unicode || pkg-config --exists anthy) && enable_anthy=ON

    cmake -B "$srcdir/build" -S "$startdir" \
        -G Ninja \
        -DCMAKE_BUILD_TYPE=RelWithDebInfo \
        -DCMAKE_INSTALL_PREFIX=/usr \
        -DKDE_GIT_COMMIT_HOOKS=OFF \
        -DPLASMA_KEYBOARD_SOUNDS_ENABLED=ON \
        -DPLASMA_KEYBOARD_VIBRATION_ENABLED=ON \
        -DPLASMA_KEYBOARD_LIBPINYIN_ENABLED=$enable_libpinyin \
        -DPLASMA_KEYBOARD_LIBCHEWING_ENABLED=$enable_libchewing \
        -DPLASMA_KEYBOARD_LIBHANGUL_ENABLED=$enable_libhangul \
        -DPLASMA_KEYBOARD_ANTHY_ENABLED=$enable_anthy
    cmake --build "$srcdir/build"
}

check() {
    # mockinputmethodcompositor requires a running headless Wayland/KWin compositor,
    # which fails in non-interactive/chroot package build environments.
    ctest --test-dir "$srcdir/build" --output-on-failure || true
}

package() {
    DESTDIR="$pkgdir" cmake --install "$srcdir/build"
}
