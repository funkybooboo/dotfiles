# 000623-orca-slicer.sh -- OrcaSlicer, the nix tier (DEB-10 trust-table pass)
# Installs: orca-slicer via the NIX tier (was Flathub: community-built,
#            no per-app signatures, unpinned update stream -- nixpkgs
#            carries it, PR-reviewed, hash-locked by the flake pin,
#            cache-signed; the version rides the pin, rolled by 000600.
#            The project also publishes its own sha256'd flatpak bundle
#            and AppImage, but nix is the stronger tier)
# Links:    ~/.local/share/applications/orca-slicer.desktop (the DEB-6
#            lesson: Exec and Icon through the stable ~/.nix-profile
#            symlink, never a /nix/store path)
# Note:    the OLD flatpak (and its install migration, 000571) left the
#           tree with this story -- the flatpak's removal on machines
#           that still have it is a DIRECT ACT outside migrations
#           (the 2026-12-18 operator ruling). OrcaSlicer's profiles
#           live under plain XDG config and carry over untouched.
# Gate:    launcher shows OrcaSlicer, it launches, the printer profiles
#          list is intact.

[[ -n "${_COMMON_LOADED:-}" ]] || source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

section "orca-slicer"

install_nix .#orca-slicer

link_file "$DOTFILES_HOME/.local/share/applications/orca-slicer.desktop" \
  "$HOME/.local/share/applications/orca-slicer.desktop"
if command -v update-desktop-database &>/dev/null; then
  update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true
fi

ok "orca-slicer"
