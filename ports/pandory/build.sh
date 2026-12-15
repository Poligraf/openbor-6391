#!/bin/sh
# Builds OpenBOR 6391 for the Pandory DX (Linaro GCC 6.3.1, ARMv7-A NEON hard-float, the device's SDL 2.0.7).
# Usage: sh ports/pandory/build.sh [--package <dir>]
#   PANDORYDX_SDK   the toolchain checkout        (default /opt/pandorydx)
#   PANDORYDX_DEPS  the bundled build inputs      (default $PANDORYDX_SDK/ports/.cache/openbor-deps)
# See ports/pandory/README.md for what the deps folder holds.
set -e

ROOT=$(cd "$(dirname "$0")/../.." && pwd)
SDK=${PANDORYDX_SDK:-/opt/pandorydx}
DEPS=${PANDORYDX_DEPS:-$SDK/ports/.cache/openbor-deps}
TC=$SDK/existing_toolchain_gcc_6.3.1_linaro/bin/arm-linux-gnueabihf
PACKAGE=""
if [ "$1" = "--package" ]; then PACKAGE="$2"; fi

fail() { echo "build.sh: $*" >&2; exit 1; }

# 1. the toolchain and the device's libraries
[ -x "${TC}-gcc" ] || fail "no Linaro GCC at ${TC}-gcc (is PANDORYDX_SDK the toolchain checkout?)"
[ -f "$SDK/libraries_from_pandoradx/libSDL2-2.0.so.0.7.0" ] || fail "no device SDL2 in $SDK/libraries_from_pandoradx"

# 2. the bundled inputs: headers, and the libraries the device does not have
for H in SDL.h SDL2_framerate.h png.h ogg/ogg.h vorbis/codec.h vpx/vpx_decoder.h; do
    [ -f "$DEPS/include/$H" ] || fail "missing header $DEPS/include/$H (see ports/pandory/README.md)"
done
for L in libSDL2_gfx-1.0.so.0 libpng16.so.16 libvorbis.so.0 libvorbisfile.so.3 libogg.so.0 libvpx.so.12; do
    [ -f "$DEPS/lib/$L" ] || fail "missing library $DEPS/lib/$L (see ports/pandory/README.md)"
done
# libvpx.so.12 refuses a program built with older vpx headers (decoder ABI 12 needs the headers of libvpx 1.8 or newer;
# the headers in engine/android/jni/openbor/include/vpx are too old and made vpx_codec_dec_init fail)
grep -q 'define VPX_IMAGE_ABI_VERSION (5)' "$DEPS/include/vpx/vpx_image.h" || fail "$DEPS/include/vpx is too old for libvpx.so.12 (needs VPX_IMAGE_ABI_VERSION 5)"
# the linker wants the unversioned names
for PAIR in libSDL2_gfx:libSDL2_gfx-1.0.so.0 libpng16:libpng16.so.16 libvorbis:libvorbis.so.0 \
            libvorbisfile:libvorbisfile.so.3 libogg:libogg.so.0 libvpx:libvpx.so.12; do
    N=${PAIR%%:*}; V=${PAIR#*:}
    [ -e "$DEPS/lib/$N.so" ] || ln -s "$V" "$DEPS/lib/$N.so"
done

# 3. a clean build (stale objects from another target break the link)
cd "$ROOT/engine"
make BUILD_PANDORYDX=1 PANDORYDX_SDK="$SDK" PANDORYDX_DEPS="$DEPS" clean >/dev/null 2>&1 || true
make BUILD_PANDORYDX=1 PANDORYDX_SDK="$SDK" PANDORYDX_DEPS="$DEPS" -j"$(nproc)"
[ -x OpenBOR ] || fail "no OpenBOR binary"

# 4. the checks: ARMv7-A with NEON and VFPv4, glibc 2.26 or older, no build-machine paths, no RUNPATH
ATTR=$(${TC}-readelf -A OpenBOR)
echo "$ATTR" | grep -q 'Tag_CPU_name: "7-A"' || fail "not a Cortex-A binary"
echo "$ATTR" | grep -q 'VFPv4' || fail "not VFPv4"
echo "$ATTR" | grep -q 'NEON' || fail "no NEON"
GLIBC=$(${TC}-readelf -V OpenBOR | grep -o 'GLIBC_[0-9.]*' | sed 's/GLIBC_//' | sort -uV | tail -1)
[ "$(printf '%s\n2.26\n' "$GLIBC" | sort -V | tail -1)" = "2.26" ] || fail "needs glibc $GLIBC (device has 2.26)"
${TC}-readelf -d OpenBOR | grep -qE 'RUNPATH|RPATH' && fail "the binary has a RUNPATH"
strings OpenBOR | grep -qE '^/(home|opt|tmp|mnt)/' && fail "a build-machine path is in the binary (run strip)"
echo "build.sh: OpenBOR built, glibc up to $GLIBC, ARMv7-A NEON VFPv4"

if [ -n "$PACKAGE" ]; then
    sh "$ROOT/ports/pandory/package.sh" "$PACKAGE"
fi
