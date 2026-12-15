#!/bin/sh
# Host-native test of the cabinet keys (engine/sdl/control.h) with two mutants that must fail.
# Usage: sh ports/pandory/tests/keys_test.sh [dir with the SDL 2.0.7 headers]
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
ENG="$HERE/../../../engine"
INC=${1:-${PANDORYDX_SDK:-/opt/pandorydx}/ports/.cache/openbor-deps/include}
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
CTL="$HERE/../../../engine/sdl/control.h"
cc -Wall -I"$INC" -I"$ENG/source/gamelib" -I"$ENG/sdl" -o "$T/ok" "$HERE/keys_test.c" && "$T/ok"
# mutants: player 2 button 2 on player 1's key, and player 2 Select back on Escape
for M in "s/CONTROL_DEFAULT2_FIRE2\t\tSDL_SCANCODE_L/CONTROL_DEFAULT2_FIRE2\t\tSDL_SCANCODE_K/" \
         "s/CONTROL_ESC2                SDL_SCANCODE_9/CONTROL_ESC2                SDL_SCANCODE_ESCAPE/"; do
    sed "$M" "$CTL" > "$T/mut_control.h"
    cmp -s "$CTL" "$T/mut_control.h" && { echo "keys_test: the mutant did not change the header"; exit 1; }
    cc -Wall -I"$INC" -I"$ENG/source/gamelib" -I"$ENG/sdl" -DCONTROL_HEADER="\"$T/mut_control.h\"" -o "$T/mut" "$HERE/keys_test.c"
    if "$T/mut" >"$T/mut.out" 2>&1; then echo "keys_test: a mutant PASSED, the test is worthless"; exit 1; fi
    grep -q FAIL "$T/mut.out" || { echo "keys_test: the mutant ran without a FAIL line"; exit 1; }
    echo "mutant failed as it must: $(grep -m1 FAIL "$T/mut.out")"
done
echo "keys_test.sh: all good"
