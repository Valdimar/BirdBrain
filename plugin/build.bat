@echo off
rem Builds libs\_birdbrain.dll with MSYS2 (MINGW32). Unload BirdBrain in game first.
cd /d "%~dp0"
set MSYSTEM=MINGW32
set CHERE_INVOKING=1
"C:\msys64\usr\bin\bash.exe" -lc "sh build.sh"
pause
