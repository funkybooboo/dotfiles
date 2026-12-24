# DEB-13: OrcaSlicer renders again

As the operator, I want to open a model and see it on the plate, so
the slicer is a tool I can use, not a UI that parses zips into a
blank center.

**Status**: doing (the flatpak is installed and live; the gate is
the operator's next Cults3D import)

## What shipped

- **The render diagnosis** -- the nix build's gate was "launches
  clean," and it did; but launching is not rendering, and the
  first render test since the Dec 18 move failed: the 3D plate
  never drew. The logs said it outright -- "Wayland detected,
  using EGL" then "Unable to init GLAD OpenGL loader," twice, in
  both runs. The closure explains why: libglvnd and mesa-libgbm
  only, no Mesa of its own, so the EGL dispatcher leans on the
  system vendor inside a nix-glibc process -- the LocalSend
  class, which this machine's Meteor Lake stack fails. The X11
  escape hatch died earlier still: GL canvas widget construction
  cascade (Gtk-CRITICAL gesture/realize failures).
- **The move-back, by the DEB-10 conventions** -- the nix profile
  entry removed, the install migration and its desktop file
  deleted from the tree (git history holds them), the flake's
  orca-slicer attribute retired with the evidence in its place,
  the trust-table row flipped to tier 5 with both live tests on
  record. Flathub's com.orcaslicer.OrcaSlicer 2.5.4 (newer than
  the nix 2.5.3), sandboxed GL, configs untouched under
  ~/.config/OrcaSlicer (the flatpak binds home). One catch caught
  in time: the launcher-dedupe shadow carried the same desktop ID
  the flatpak exports -- it would have hidden the new entry; it
  left with the nix leg.
- **The honest alternative on the record** -- upstream's own
  AppImage (tier 2, system GL like a native app) would likely
  render and is the stronger tier; it stays the untested future
  option. The flatpak is the proven configuration: it rendered
  before the move.
- **The convergence migration** (`000594`) -- the operator called
  the gap: after the move-back, no migration produced OrcaSlicer,
  so a fresh machine got nothing. The flatpak install is a
  migration again (`install_flatpak`, idempotent), with the render
  evidence and the real gate -- the plate draws -- written into
  its header. An install migration, not a move migration; the
  DEB-10 convention keeps its shape.

## Acceptance criteria

- [ ] Given a Cults3D zip imported in OrcaSlicer, when the
  project opens, the 3D plate renders
- [ ] The launcher lists OrcaSlicer exactly once, and it launches
