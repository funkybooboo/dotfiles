# DEB-11: Thunar's right-click actions work

As the operator, I want the file manager's right-click actions to
run what they promise, so the desktop file flow never drops me to a
shell for work the menu already offers.

**Status**: doing (the archive leg shipped 2026-12-23; the terminal
leg is open -- facts verified, fix not chosen yet)

## What shipped

- **The archive context menu** -- `000592` installs
  thunar-archive-plugin + xarchiver. The plugin had never been
  installed (thunar arrived in `000554` alone), and it is inert
  without a GUI backend it recognizes -- the CLI tools (unzip, 7z,
  bsdtar) never counted. xarchiver is the backend: tier 1 pacman,
  the lightest GTK frontend (file-roller drags in GNOME deps).
  Trap: Thunar loads plugins at startup only -- a running instance
  needs `thunar -q` before the entries attach.

## Acceptance criteria

- [x] Given a .zip in Thunar, when right-clicked, Extract Here
  appears and extracts in place
- [ ] Given a directory in Thunar, when Open Terminal is clicked, a
  ghostty window opens in that directory. Today it errors: exo
  reports no preferred TerminalEmulator and no fallback. Verified
  on the machine: ghostty is installed, its desktop file carries
  the X-TerminalArg* keys exo's terminal format uses, and exo
  4.20 no longer ships the helpers database the old fallback
  scanned -- so the fix leg starts from a live diagnosis of how
  exo-open 4.20 discovers terminals, then lands as tracked
  config (the xfce4 config tree) or a package, never a hand edit
  on this machine alone.
