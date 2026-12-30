#!/bin/sh
# Builds Ephinea_Launcher-x86_64.AppImage. Needs curl, bwrap (bubblewrap), strip and the internet for conda-forge's packages.
set -e
cd "$(dirname "$0")"
mkdir -p build && cd build
get() {
    [ -f "$1" ] || curl -fsSL -o "$1" "$2"
    echo "$3  $1" | sha256sum -c --quiet
    chmod +x "$1"
}
get micromamba https://github.com/mamba-org/micromamba-releases/releases/download/2.10.0-1/micromamba-linux-64 \
    73ffc9f5294c552c6abf3c647a014e3076a19e6dccd01286302e923a1cba9d1d
get appimagetool https://github.com/AppImage/appimagetool/releases/download/continuous/appimagetool-x86_64.AppImage \
    e8c1169c4af66c3184d7ee110713d4be04befe671fa358e2c1591ee840553b03
get runtime https://github.com/AppImage/type2-runtime/releases/download/continuous/runtime-x86_64 \
    617aa77314d57c8b8e4fae9c3f0b35af7b30d5529cb69e98f64f92510ed98a46

rm -rf AppDir
export MAMBA_ROOT_PREFIX="$PWD/mamba" CONDA_OVERRIDE_GLIBC=2.28 CONDA_OVERRIDE_ARCHSPEC=x86_64
mkdir -p AppDir/usr
# The packages keep the path they were installed to, so give them one that says nothing about this PC.
bwrap --dev-bind / / --tmpfs /opt --bind "$PWD/AppDir/usr" /opt/ephinea-launcher \
    ./micromamba create -y -q -p /opt/ephinea-launcher --no-rc --override-channels -c conda-forge \
    python=3.13 pygobject pycairo gtk4 ca-certificates adwaita-icon-theme fonts-conda-forge
sh ../trim.sh AppDir/usr
find mamba/pkgs -type d -path '*/info/licenses' | while read -r l; do       # of everything that is packed
    p=$(basename "${l%/info/licenses}"); mkdir -p "AppDir/usr/share/licenses/$p"
    cp -r "$l/." "AppDir/usr/share/licenses/$p/"
done
install -m755 ../../ephinea-launcher AppDir/usr/bin/ephinea-launcher
AppDir/usr/bin/python3 ../icon.py AppDir/io.github.jacob7122.EphineaLauncher.png
ln -sf io.github.jacob7122.EphineaLauncher.png AppDir/.DirIcon
cat > AppDir/io.github.jacob7122.EphineaLauncher.desktop <<D
[Desktop Entry]
Type=Application
Name=Ephinea PSOBB (unofficial launcher)
Comment=Unofficial fan-made launcher for Phantasy Star Online Blue Burst
Exec=ephinea-launcher
Icon=io.github.jacob7122.EphineaLauncher
Categories=Game;
D
cat > AppDir/AppRun <<'D'
#!/bin/sh
export APPDIR="${APPDIR:-$(dirname "$(readlink -f "$0")")}"
exec "$APPDIR/usr/bin/python3" -sEB "$APPDIR/usr/bin/ephinea-launcher" "$@"
D
chmod +x AppDir/AppRun
ARCH=x86_64 ./appimagetool --appimage-extract-and-run --no-appstream --runtime-file runtime \
    AppDir ../../Ephinea_Launcher-x86_64.AppImage
