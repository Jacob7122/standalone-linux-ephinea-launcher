#!/bin/sh
# Builds patch.exe (32-bit, only needs clang, lld and llvm) and puts it into ../ephinea-launcher.
cd "$(dirname "$0")" && set -e
cat > k.def <<D
LIBRARY KERNEL32.dll
EXPORTS
CreateFileW@28
WriteFile@20
LoadLibraryW@4
GetProcAddress@8
GetCommandLineW@0
Sleep@4
GetTickCount@0
ExitProcess@4
WideCharToMultiByte@32
SetCurrentDirectoryW@4
D
llvm-dlltool -m i386 -k -d k.def -l k.lib
clang --target=i686-pc-windows-msvc -O1 -ffreestanding -fno-builtin -fno-stack-protector -Wall -c patch.c -o patch.obj
lld-link /nologo /machine:x86 /nodefaultlib /entry:start /subsystem:console /safeseh:no /out:patch.exe patch.obj k.lib
rm -f k.def k.lib patch.obj
python3 - <<'PY'
import base64, re
s = open("../ephinea-launcher").read()
code = base64.encodebytes(open("patch.exe", "rb").read()).decode()
s, n = re.subn(r'(?m)^PATCH_EXE = """\n[^"]*"""', lambda _: 'PATCH_EXE = """\n' + code + '"""', s)
assert n == 1
open("../ephinea-launcher", "w").write(s)
PY
