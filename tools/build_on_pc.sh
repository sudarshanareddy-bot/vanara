#!/bin/bash
# Makes a Windows build on Reddy's computer (Git Bash), without Godot's export templates:
# the program itself is taken from an earlier build, and this game's pack is put behind it.
#   tools/build_on_pc.sh "Vanara Powers Playground" "../Powers Playground" "../Combo Test 8/Vanara Combo Test 8.exe"
# The earlier build must have been made with the same version of Godot. Godot runs once first: --import
set -e
name="$1"; out="$2/$1.exe"; from="$3"
godot="${GODOT:-/c/Users/$USERNAME/Downloads/Godot_v4.8-stable_win64.exe/Godot_v4.8-stable_win64_console.exe}"
tmp="$(mktemp -d)"
"$godot" --headless --path . -s res://slice/poly/bake.gd > "$tmp/bake.log" 2>&1 # the bodies, laid down ready
"$godot" --headless --path . --export-pack "Windows Desktop" "$(cygpath -w "$tmp")\\game.pck" > "$tmp/export.log" 2>&1
"$godot" --headless --path . -s res://slice/poly/bake.gd -- clear > /dev/null 2>&1
[ -s "$tmp/game.pck" ] || { cat "$tmp/export.log"; exit 1; }
num() { local n=$1 i; for ((i = 0; i < $2; i++)); do printf "\\x$(printf %02x $(((n >> (8 * i)) & 255)))"; done; }
size=$(stat -c %s "$from")
was=$(tail -c 12 "$from" | head -c 8 | od -An -tu8 | tr -d ' ')
start=$((size - 12 - was)) # where the earlier pack begins
n=$(stat -c %s "$tmp/game.pck"); pad=$(((8 - (start + n + 12) % 8) % 8))
mkdir -p "$2"
{ head -c "$start" "$from"; cat "$tmp/game.pck"; head -c "$pad" /dev/zero; num $((n + pad)) 8; printf GDPC; } > "$out"
at=$(head -c 4096 "$out" | grep -abo 'pck' | head -1 | cut -d: -f1) # the header must know the new size
for try in 1 2 3 4 5 6; do # the virus scanner may still hold the new file
	num $((n + pad + 12)) 4 | dd of="$out" bs=1 seek=$((at + 16)) conv=notrunc status=none 2> /dev/null && break
	[ $try = 6 ] && { echo "could not finish $out"; exit 1; }
	sleep 5
done
rm -r "$tmp"
ls -la "$out"
