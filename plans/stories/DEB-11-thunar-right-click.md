# DEB-11: Thunar's right-click actions work

As the operator, I want the file manager's right-click actions to
run what they promise, so the desktop file flow never drops me to a
shell for work the menu already offers.

**Status**: done (both legs shipped and operator-gated 2026-12-23)

## What shipped

- **The archive context menu** -- `000592` installs
  thunar-archive-plugin + xarchiver. The plugin had never been
  installed (thunar arrived in `000554` alone), and it is inert
  without a GUI backend it recognizes -- the CLI tools (unzip, 7z,
  bsdtar) never counted. xarchiver is the backend: tier 1 pacman,
  the lightest GTK frontend (file-roller drags in GNOME deps).
  Trap: Thunar loads plugins at startup only -- a running instance
  needs `thunar -q` before the entries attach.
- **The terminal category** -- one line of tracked config:
  `xfce4/helpers.rc` names `TerminalEmulator=ghostty`, symlinked
  live like every other config file on the machine (pure config,
  no migration). exo 4.20 ships no helpers database and its only
  hardcoded fallback is xfce4-terminal, which this machine has
  never had -- the category simply had nothing to launch. Trap:
  exo-open's CLI parameter for TerminalEmulator is a command to
  RUN, not a working directory; a directory argument surfaces as
  ghostty's "invalid field" complaint, while Thunar passes
  nothing and lands the folder via the spawn working directory.

## Acceptance criteria

- [x] Given a .zip in Thunar, when right-clicked, Extract Here
  appears and extracts in place
- [x] Given a directory in Thunar, when Open Terminal is clicked, a
  ghostty window opens in that directory (operator-verified live;
  the exo-open command-parameter detour is on the record in
  history/)
