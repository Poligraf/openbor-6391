OpenBOR 6391 for Pandory DX
===========================

OpenBOR is an open engine for side-scrolling beat-'em-ups. This is version 6391 (the
DCurrent/openbor tree at tag v6391), built for the Pandory DX cabinet.
Upstream: https://github.com/DCurrent/openbor  (this port: https://github.com/Poligraf/openbor-6391, branch 6391-pandorydx)

WHAT YOU MUST ADD
  Game packs (.pak files) are not included. Copy them into:
    <card>/pandory/openbor/openbor-6391/Paks/
  OpenBOR starts with no pak and shows nothing to play until one is there.

START
  Start it from the menu (roms_pandory: ob6391). Nothing is extracted on the first start.

CABINET CONTROLS (both players have the same buttons in the same order)
                 Player 1         Player 2
  Move           arrow keys       PageUp, PageDown, Home, End = up, down, left, right
  Buttons 1-6    A B C D E F      K L M N O P   (the game's attack, jump, special, etc.)
  Start          1                2
  Select         I                9             (Select = the engine's Escape key)
  The screenshot key (F12) is not on the cabinet. Players 3 and 4 use game controllers.

IF YOU RAN AN EARLIER BUILD
  The game keeps its settings (keys and screen options) per pak in Saves/<pak name>.cfg.
  Delete that file once after updating, or the old key settings stay. (The game always starts full screen.)

SCREEN
  The picture is scaled by the GPU to the 640x480 screen. A whole-number factor when the game's picture
  fits at 1x or more (a 320x240 game is doubled, sharp pixels); otherwise it is fitted to the screen
  keeping its shape (a 960x480 game shrinks to 640x320, smooth). The first lines of Logs/OpenBorLog.txt
  say which ("display: 640x480, game 960x480, fit 0.67x"). The options menu still changes it.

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
