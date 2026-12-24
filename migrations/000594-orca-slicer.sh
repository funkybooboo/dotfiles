# 000594-orca-slicer.sh -- OrcaSlicer, the flatpak tier (DEB-13)
# Installs: com.orcaslicer.OrcaSlicer (Flathub, official upstream build)
# Links:    --
# Note: One piece of software = one migration. The flatpak is back BY
#       RENDER TEST (2026-12-23, the move-back): the nix build launched
#       clean but never drew -- its closure is libglvnd+gbm only, no
#       Mesa of its own, and the system EGL vendor inside a nix-glibc
#       process fails GLAD init on this machine (the LocalSend class);
#       the X11/GLX path died earlier still, in GL canvas widget
#       construction. Flathub's sandboxed GL is the tier that works and
#       carries current (2.5.4 at this writing); the trust-table row in
#       packages.md holds the evidence. The flathub remote is
#       provisioned by 000301. Configs are NOT sandboxed -- the old
#       flatpak-era note claimed ~/.var/app; the current flatpak binds
#       home, so profiles live at plain ~/.config/OrcaSlicer and
#       crossed both tier moves unchanged. Model files open via the
#       xdg file portal. The upstream AppImage (tier 2, system GL) is
#       the untested future option if the stronger tier is wanted.
#       Upstream: https://github.com/SoftFever/OrcaSlicer
# Gate:    OrcaSlicer launches and the 3D plate RENDERS an imported
#          model -- launching clean is not the gate; the nix era
#          taught that.

[[ -n "${_COMMON_LOADED:-}" ]] || source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

section "orca-slicer"

install_flatpak com.orcaslicer.OrcaSlicer

ok "orca-slicer"
