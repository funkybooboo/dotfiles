# DEB-12: the launcher lists each app once

As the operator, I want the application launcher to list each
application exactly once, so the launcher reads as a reliable
index of what is installed.

**Status**: doing (the fix is live; the gate is the operator's
next launcher look)

## What shipped

- **Two NoDisplay shadows** (`000593`) -- the launcher listed two
  OrcaSlicers (the repo hand-file from `000623` plus the nix
  package's own desktop file) and two Neovims (the repo hand-file
  from `000319` plus pacman's Terminal=true one). Same Name,
  different desktop IDs -- both visible. One shadow per packaged
  ID in ~/.local/share/applications (XDG_DATA_HOME outranks the
  nix profile and /usr/share): full functional copies with
  NoDisplay=true, so mime defaults and the orcaslicer:// scheme
  keep resolving to the same Exec.
- **The scan that bounded it** -- every .desktop across all six
  data dirs, grouped by visible Name: the only other collisions
  (ledger-live, chromium-browser, rpi-imager) are same-ID pairs
  where ~/.local already wins by spec -- single entries, no
  action. Quickshell's DesktopEntries is spec-compliant
  (ID-keyed, XDG_DATA_HOME wins, NoDisplay filtered), so the
  near-duplicates never listed twice.

## Acceptance criteria

- [ ] The launcher lists OrcaSlicer exactly once, and it launches
- [ ] The launcher lists Neovim exactly once, and it launches
