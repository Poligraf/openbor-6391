# OpenBOR 6391 for the Pandory DX

This branch (`6391-pandorydx`, from tag `v6391`) builds OpenBOR for the Pandory DX cabinet: Linaro GCC 6.3.1,
ARMv7-A with NEON, and the device's own SDL 2.0.7. The device zip is made from it with `package.sh`.

## Changes from v6391

* `engine/Makefile`: a `BUILD_PANDORYDX=1` target. No build-machine paths: the toolchain comes from `PANDORYDX_SDK`
  (default `/opt/pandorydx`), the bundled inputs from `PANDORYDX_DEPS`. The binary has no RUNPATH.
* `engine/sdl/control.h`, `engine/openbor.c`: with `-DPANDORYDX`, the cabinet keys for both players (table below);
  Select is Escape (the cabinet has no Escape key). Upstream keys are unchanged for every other build.
* `engine/sdl/sdlport.h`: `stricmp`/`strnicmp` for the Pandory build (they were defined only for `LINUX`).
* `engine/sdl/video.c`: three calls that SDL 2.0.7 on the device asserts on (its assertions are on, so each one
  shows a dialog): `SDL_GetWindowFlags` before the window exists; `SDL_DestroyTexture` on a texture that is not
  there yet; and the texture destroyed after its renderer, which frees it. The order and the NULL checks are the only changes.
* `engine/openbor.c`, `engine/sdl/video.c` (Pandory build only): the SDL renderer instead of OpenGL, fullscreen desktop, and the GPU does
  the scaling (nothing on the CPU). A whole-number factor when the game's picture fits at 1x or more (sharp pixels:
  320x240 on 640x480 is 2x), otherwise the picture is fitted to the screen keeping its shape, smooth (a 960x480 module on
  640x480 is 0.67x, 640x320). The engine logs one line: `display: 640x480, game 960x480, fit 0.67x`. The options menu still changes
  fullscreen, stretch and the filter.
* `engine/source/webmlib/vidplay.c`: a failed libvpx start now stops that video instead of carrying on with empty queues.
* `ports/pandory/`: this README, `build.sh`, `package.sh`, the launcher `ob6391.sh` (goes to `roms_pandory/scripts/`)
  and `README.txt` (goes into the device zip).

## Build

You need the toolchain checkout (`/opt/pandorydx`, the Pandory toolchain repo), and these inputs in
`$PANDORYDX_SDK/ports/.cache/openbor-deps/` (or `PANDORYDX_DEPS`):

| Folder | What |
|---|---|
| `include/` | SDL 2.0.7 headers (`SDL.h` and the rest of `include/` from `libsdl-org/SDL` at `release-2.0.7`), `SDL2_framerate.h` (from `ferzkopp/SDL2_gfx`), `png.h` (libpng 1.6), `ogg/`, `vorbis/` headers, and `vpx/` headers **from libvpx 1.8 or newer** (not the old ones in `engine/android/jni/openbor/include/vpx`: `libvpx.so.12` refuses a program built with them, `vpx_codec_dec_init` fails with an ABI mismatch and the intro video crashed the game) |
| `lib/` | `libSDL2_gfx-1.0.so.0`, `libpng16.so.16`, `libvorbis.so.0`, `libvorbisfile.so.3`, `libogg.so.0`, `libvpx.so.12`: the device does not have these. `build.sh` adds the unversioned links the linker needs. |

The `lib/` files are the ones from the released `openborv2.zip` (`pandory/openbor/libs/`). `libSDL2` itself, `libz`,
`libstdc++` and the rest of the libraries come from `$PANDORYDX_SDK/libraries_from_pandoradx`.

```sh
sh ports/pandory/build.sh                    # clean build, then the ABI checks
sh ports/pandory/build.sh --package dist     # the same, then dist/openbor-6391.zip
```

The checks: ARMv7-A, VFPv4 and NEON, glibc 2.26 or older, no RUNPATH, no build-machine paths.

## The device zip

```
openbor-6391/
  pandory/openbor/openbor-6391/     OpenBOR (stripped), libs/, README.txt, LICENSE.txt, Paks/ (empty), Saves/, Logs/, ScreenShots/
  roms_pandory/scripts/ob6391.sh    the launcher
```

The game folder keeps the path of the earlier release (`pandory/openbor/openbor-6391`), so paks and saves on a card stay where they are.

## Cabinet controls

Both players have the same buttons in the same order (see `engine/sdl/control.h`, tested by `tests/keys_test.sh`):

| | Player 1 | Player 2 |
|---|---|---|
| Move | arrows | PageUp, PageDown, Home, End (up, down, left, right) |
| Buttons 1-6 | `A` `B` `C` `D` `E` `F` | `K` `L` `M` `N` `O` `P` |
| Start | `1` | `2` |
| Select (= Escape) | `I` | `9` |

Settings are kept per pak in `Saves/<pak>.cfg`; a card that ran an earlier build has the old keys saved there.

## Verified and not verified

* Verified here: the build (`build.sh`); the binary's ABI, NEEDED list, GLIBC level and SDL imports (75 SDL functions, all
  on the device's SDL 2.0.7 except the two framerate functions, which come from `libSDL2_gfx`); a start under `qemu-arm`
  with the SDL dummy drivers, with the engine's own log written and the game shut down.
* **Not verified**: the button test on the device or in a PC build (playbook 8.7): every cabinet key has to be pushed through
  the game's input path and the state checked. The picture at 640x480 and 1280x720 (playbook 5.3). Sound on the device
  (the launcher's `audio:` line and `AUDIODEV`). Gameplay with paks. Speed.
* Before a release the device log (`openbor-launch.log`) needs to show the `audio:` line and the exit code.
