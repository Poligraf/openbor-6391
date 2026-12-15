#!/bin/sh
# Packages the built OpenBOR 6391 as openbor-6391.zip, laid out for the card's root (one wrapper folder).
# Usage: sh ports/pandory/package.sh <outdir>      (run build.sh first)
set -e
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
DEPS=${PANDORYDX_DEPS:-${PANDORYDX_SDK:-/opt/pandorydx}/ports/.cache/openbor-deps}
TC=${PANDORYDX_SDK:-/opt/pandorydx}/existing_toolchain_gcc_6.3.1_linaro/bin/arm-linux-gnueabihf
OUT=${1:?usage: package.sh <outdir>}
[ -x "$ROOT/engine/OpenBOR" ] || { echo "package.sh: build first (ports/pandory/build.sh)" >&2; exit 1; }

OUT=$(mkdir -p "$OUT" && cd "$OUT" && pwd)
STAGE="$OUT/stage"
rm -rf "$STAGE"
W="$STAGE/openbor-6391"
G="$W/pandory/openbor/openbor-6391"
mkdir -p "$G/libs" "$G/Paks" "$G/Saves" "$G/ScreenShots" "$G/Logs" "$W/roms_pandory/scripts"

# the binary, stripped (the unstripped copy stays in engine/OpenBOR.elf for crash addresses)
cp "$ROOT/engine/OpenBOR" "$G/OpenBOR"
"${TC}-strip" "$G/OpenBOR"
chmod 755 "$G/OpenBOR"

# the libraries the device does not have, by their real file names (the binary's NEEDED names)
for L in libSDL2_gfx-1.0.so.0 libpng16.so.16 libvorbis.so.0 libvorbisfile.so.3 libogg.so.0 libvpx.so.12; do
    cp -L "$DEPS/lib/$L" "$G/libs/$L"
    chmod 644 "$G/libs/$L"
done

cp "$ROOT/ports/pandory/README.txt" "$G/README.txt"
# the project folder holds one README too (playbook 13.1: several games in one project)
cp "$ROOT/ports/pandory/README.txt" "$W/pandory/openbor/README.txt"
cp "$ROOT/LICENSE" "$G/LICENSE.txt"
cp "$ROOT/ports/pandory/ob6391.sh" "$W/roms_pandory/scripts/ob6391.sh"
chmod 755 "$W/roms_pandory/scripts/ob6391.sh"

rm -f "$OUT/openbor-6391.zip"
(cd "$STAGE" && zip -q -r -X "$OUT/openbor-6391.zip" openbor-6391)
rm -rf "$STAGE"
echo "package.sh: $OUT/openbor-6391.zip"
