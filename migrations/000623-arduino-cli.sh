# 000623-arduino-cli.sh -- Arduino CLI toolchain for the Nano (the
# 8-bit computer's real-hardware leg)
# Installs: arduino-cli from [extra] -- compile, upload, serial
#            monitor from the terminal. The IDE is deliberately absent:
#            arduino-ide is AUR-only in the Arch world (policy excludes
#            it), and the CLI is the same engine the IDE runs
#            underneath; the operator works terminal-first (the
#            8bit-computer repo is all scripts and tasks) and asked for
#            the CLI.
# Installs: arduino-language-server from [extra] (0.7.7, current
#            upstream) -- the neovim leg, consumed by
#            nvim/lua/plugins/arduino.lua. Rides pacman, not mason (a
#            deliberate break with the clangd precedent in c-cpp.lua):
#            the operator pointed at the [extra] package, its deps are
#            arduino-cli and clang (the clangd it wraps -- so the whole
#            toolchain rides one migration), and a mason copy would
#            shadow /usr/bin inside nvim's PATH; exactly one copy,
#            the migration's.
# Note:     arduino-fwuploader is deliberately absent -- "Update the
#            firmware or add SSL certificates for any Arduino with
#            WINC or NINA Wi-Fi" (its own description): companion
#            WiFi coprocessors on IoT-series boards. The classic Nano's
#            ATmega328P has none; sketch upload is arduino-cli's job.
# Core:     arduino:avr (the Nano's board package -- bundles avrdude
#            and the avr-gcc toolchain, so no extra packages) via
#            `arduino-cli core install` into ~/.arduino15. Idempotent
#            (installed = a skip); network-dependent, so a failure
#            warns and a later re-run converges.
# Groups:   uucp -- serial ports on Arch are root:uucp 660; without
#            membership upload and monitor get "Permission denied" on
#            /dev/ttyUSB0. Log out and back in for it to take effect
#            (the 000325 input-group pattern).
# Note:     the Nano's sketches live in the 8bit-computer repo as
#            crumb/arduino/*.c; the CLI wants <name>/<name>.ino, so
#            they are compiled through a copy step (that repo's
#            concern, documented there).
# Note:     USBGuard (000608/000619) intercepts the Nano before udev
#            sees it: the first plug-in pops the prompt and lands
#            blocked. Bless it once with `usb` ->
#            `usbguard allow-device <id> --permanent` (the 000618
#            ledger lesson).
# Note:     clones with the old bootloader upload at 57600 baud; if
#            upload fails with "not in sync", add the cpu option:
#            --fqbn arduino:avr:nano:cpu=atmega328old. Genuine Nano
#            (FT232RL) and CH340 clones both enumerate as /dev/ttyUSB0
#            with in-tree drivers.
# Gate:     `groups` lists uucp after re-login; `arduino-cli board
#            list` shows the Nano on /dev/ttyUSB0 after plug-in and
#            USBGuard allow; `arduino-cli monitor -p /dev/ttyUSB0 -c
#            baudrate=57600` shows the board's Serial output (every
#            crumb/arduino sketch begins at 57600).

[[ -n "${_COMMON_LOADED:-}" ]] || source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

section "arduino-cli"

install_pacman arduino-cli arduino-language-server

# uucp: the serial-port group (the 000325 input-group pattern)
if groups "$USER" | grep -qw uucp; then
  skip "$USER already in uucp group"
elif sudo usermod -aG uucp "$USER"; then
  warn "added $USER to uucp group -- log out and back in for this to take effect"
  _add_warning "log out and back in for uucp group membership to take effect"
else
  warn "failed to add $USER to uucp group"
  _add_warning "usermod -aG uucp $USER failed; add manually: sudo usermod -aG uucp $USER"
fi

# The AVR core (Nano board package + bundled avrdude/avr-gcc). First
# run downloads the index and ~50 MB of core, printing progress live;
# re-runs are a fast skip. No capture: a network fetch behind command
# substitution is indistinguishable from a hang (the captured-wait
# lesson).
if arduino-cli core list 2>/dev/null | grep -qi "Arduino AVR Boards"; then
  skip "arduino:avr core already installed"
elif arduino-cli core install arduino:avr; then
  ok "arduino:avr core installed"
else
  warn "arduino:avr core install failed (network?)"
  _add_warning "arduino:avr core not installed -- re-run this migration, or: arduino-cli core install arduino:avr"
fi

ok "arduino-cli"
