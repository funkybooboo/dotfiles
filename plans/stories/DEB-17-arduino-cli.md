# DEB-17: the Nano toolchain on the terminal, the house way

As the operator, I want the Arduino Nano -- the 8-bit computer's
real-hardware leg -- drivable from the terminal and neovim
(compile, upload, serial monitor, LSP) as converged machine state,
so any fresh machine that plugs in a Nano is ready for it without
hand-installing sketch tooling.

**Status**: doing

## Acceptance criteria

- [ ] Given a completed migrate run, when `groups` is checked after
      a re-login, then uucp lists the operator (serial ports open
      without Permission denied).
- [ ] Given the Nano plugged in and blessed once through the
      USBGuard prompt, when `arduino-cli board list` runs, then the
      board is listed on its port; and when compile and upload run
      with --fqbn arduino:avr:nano (cpu=atmega328old for an
      old-bootloader clone), then the board accepts the sketch --
      laid out as <name>/<name>.ino (the crumb sketches are .c and
      ride the clangd lane until the 8bit-computer repo names its
      flash lane).
- [ ] Given the board accepting sketches, when `arduino-cli monitor
      -p <port> -c baudrate=57600` runs, then the board's Serial
      output streams (every crumb/arduino sketch begins at 57600).
- [ ] Given nvim open on a .ino buffer, when the language server
      attaches, then completion and diagnostics arrive --
      arduino-language-server from [extra] via migration 000623
      (pacman, not mason: the server is toolchain-coupled, useless
      without the machine's arduino-cli, unlike the editor-generic
      clangd; -fqbn pinned in nvim/lua/plugins/arduino.lua).
- [ ] Given tools/lint.sh runs, when the docs count and index cite
      000623, then docs and migration tree agree --
      arduino-fwuploader documented absent on purpose (WINC/NINA
      companion WiFi firmware; the classic Nano has no companion
      module).
