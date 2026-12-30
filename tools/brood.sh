#!/bin/bash
# Makes the rakshasas' clips again, four at a time, and measures them: tools/brood.sh [r_warrior r_scout ...]
cd "$(dirname "$0")/.." || exit 2
[ $# -gt 0 ] || set -- $(ls slice/anim/people/r_*.gd | xargs -n1 basename | sed 's/.gd$//')
one() {
	godot --headless -s res://tools/forge_manners.gd -- "$1" 2>&1 | grep -E 'SCRIPT|Parse|clips' | grep -v 'saved 0$'
	godot --headless -s res://tools/brood_check.gd -- "$1" 2>&1 | grep -E '^r_|SCRIPT|Parse'
}
export -f one
printf '%s\n' "$@" | xargs -P4 -I{} bash -c 'one {}' >/tmp/brood.log
echo "$(grep -c '^r_' /tmp/brood.log) faults, $(grep -c SCRIPT /tmp/brood.log) broken; all in /tmp/brood.log"
