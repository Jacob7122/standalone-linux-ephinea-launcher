#!/bin/sh
# Removes what the launcher does not use from the packed environment, and debug symbols.
set -e
cd "$1"
find bin -mindepth 1 ! -name 'python3*' -delete
rm -f bin/python3*-config
rm -rf conda-meta include man sbin share/man share/doc share/gtk-doc share/info share/gir-1.0 share/locale \
    share/vala share/bash-completion share/zsh share/terminfo share/cups share/zoneinfo share/aclocal share/glib-2.0/gettext share/glib-2.0/codegen \
    lib/cmake lib/pkgconfig lib/*.a lib/libpython3*.so* lib/tcl* lib/tk* lib/libtcl* lib/libtk* lib/itcl* \
    lib/libicutest* lib/libicutu* lib/gtk-4.0/*/media lib/terminfo share/gtk-4.0/gtk4builder* \
    lib/libasan* lib/libtsan* lib/libubsan* lib/liblsan* lib/libhwasan* lib/libgfortran* lib/libgomp*
cd lib/python3.*/
rm -rf idlelib ensurepip tkinter turtledemo test pydoc_data lib2to3 config-3* site-packages/pip* \
    lib-dynload/_tkinter* lib-dynload/_test* lib-dynload/*_test*
cd - >/dev/null
find . -name '__pycache__' -type d -prune -exec rm -rf {} +
# only the small symbolic icons are used, by the folder dialog
find share/icons/Adwaita -mindepth 1 -maxdepth 1 -type d ! -name symbolic ! -name scalable -exec rm -rf {} +
find . -type f \( -name '*.so*' -o -path './bin/python3*' \) -exec strip --strip-unneeded {} + 2>/dev/null || true
