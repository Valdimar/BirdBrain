#!/bin/sh
# Build libs/_birdbrain.dll: BirdBrainModule.cpp plus nui (plugin/nui), one static 32-bit DLL.
# Needs MinGW-w64 for 32-bit Windows (MSYS2: pacman -S mingw-w64-i686-gcc; Linux/WSL:
# apt install g++-mingw-w64-i686). Unload the addon first: the game locks a loaded DLL.
set -e
cd "$(dirname "$0")"
GXX="${NUI_GXX:-i686-w64-mingw32-g++}"
command -v "$GXX" >/dev/null 2>&1 || GXX=g++   # the MSYS2 MINGW32 shell calls it g++
mkdir -p ../libs
"$GXX" -std=c++17 -O2 -m32 -shared -Wall -Wextra -Inui \
    BirdBrainModule.cpp nui/*.cpp exports.def \
    -o ../libs/_birdbrain.dll -s -static -static-libgcc -static-libstdc++
echo "built libs/_birdbrain.dll"
