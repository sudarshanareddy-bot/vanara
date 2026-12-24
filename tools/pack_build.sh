#!/bin/bash
# Splits build/windows/Vanara.exe into parts small enough to copy to the PC.
#   tools/pack_build.sh v0.10.0 /mnt/project-files/vanara-builds
set -e
out="$2/$1"; mkdir -p "$out"
split -b 23000000 -d -a 2 build/windows/Vanara.exe "$out/Vanara.exe.part"
parts=$(cd "$out" && ls Vanara.exe.part* | paste -sd+)
n=$(ls "$out"/Vanara.exe.part* | wc -l)
printf '@echo off\r\ncd /d "%%~dp0"\r\ncopy /b %s Vanara.exe\r\nif errorlevel 1 (\r\n  echo Something went wrong. The part files were kept.\r\n  pause\r\n  exit /b 1\r\n)\r\ndel Vanara.exe.part*\r\necho Done. Double-click Vanara.exe to play.\r\npause\r\n' "$parts" > "$out/Put Vanara together.bat"
sed "s/@VERSION@/$1/g; s/@PARTS@/$n/g" tools/how_to_play.txt > "$out/HOW-TO-PLAY.txt"
cp CREDITS.md HOW-TO-EDIT-LEVELS.txt "$out/"
cp docs/MAKING-LEVELS.md docs/FEEDBACK.md "$out/"
cat "$out"/Vanara.exe.part* | cmp - build/windows/Vanara.exe && echo "$n parts, whole"
