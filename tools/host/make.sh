#!/bin/bash
# Makes the light bodies of the crowd (slice/extras/host.gd) anew from the game's own people: after a change of their bodies.
# Needs python3 with numpy, scipy and fast-simplification.
cd "$(dirname "$0")/../.." || exit 2
godot --headless -s res://tools/host/dump.gd -- --blocky old-world 2>&1 | grep -E '^(r_|[a-z]+[0-9]? \[)|cannot|no picture' | cut -c1-60
python3 tools/host/thin.py && godot --headless -s res://tools/host/pack.gd -- --blocky old-world 2>&1 | grep -E '^[a-z_0-9]+ [0-9]+ '
