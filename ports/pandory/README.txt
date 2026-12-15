OpenBOR 6391 for Pandory DX
===========================

OpenBOR is an open engine for side-scrolling beat-'em-ups. This is version 6391 (the
DCurrent/openbor tree at tag v6391), built for the Pandory DX cabinet.
Upstream: https://github.com/DCurrent/openbor  (this port: https://github.com/Poligraf/6391-pandorydx, branch 6391-pandorydx)

WHAT YOU MUST ADD
  Game packs (.pak files) are not included. Copy them into:
    <card>/pandory/openbor/openbor-6391/Paks/
  OpenBOR starts with no pak and shows nothing to play until one is there.

START
  Start it from the menu (roms_pandory: ob6391). Nothing is extracted on the first start.

CABINET CONTROLS (player 1)
  Arrows ........ move (up, down, left, right)
  A B C D E F ... buttons 1-6 (the game's attack, jump, special, etc.)
  1 ............. Start (start a game, confirm in menus)
  I ............. Select = Escape (the engine's Escape key, as on a PC keyboard)
  Player 2 has no keyboard keys in this build (the upstream defaults are joystick only).
  The screenshot key (F12) is not on the cabinet.

FILES THE GAME CREATES
  openbor-launch.log  the launcher's log (sound and exit code lines); delete it to reset the log
  Logs/               OpenBOR's own log
  Saves/              settings and saves (bor.cfg); delete it to reset the options
  ScreenShots/        screenshots

SOUND AND VOLUME
  The launcher sets the stock sound card first and plays on it (AUDIODEV=internal).
  The volume knob is not followed by this build: the game's own volume is used. The
  mixer level is written to openbor-launch.log at every start.

BUNDLED LIBRARIES (in libs/)
  libpng16, libvorbis, libvorbisfile, libogg, libvpx, libSDL2_gfx. The device has SDL 2.0.7
  itself; these are not on the device.

BUILT WITH
  Linaro GCC 6.3.1 (ARMv7-A, NEON, hard float), against SDL 2.0.7.

LICENCE
  OpenBOR is free software; see LICENSE.txt. The bundled libraries keep their own licences.
