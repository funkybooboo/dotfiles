# 000593-launcher-dedupe.sh -- one launcher entry per visible app
# Installs: --
# Links:    ~/.local/share/applications/com.orcaslicer.OrcaSlicer.desktop
#           ~/.local/share/applications/org.neovim.nvim.desktop
# Note: Both are NoDisplay=true SHADOWS of packaged desktop files
#         (nix orca-slicer; pacman nvim) -- XDG_DATA_HOME outranks
#         the nix profile's share dir and /usr/share, so the
#         packaged copies stop LISTING while keeping their function
#         (mime defaults and the orcaslicer:// scheme still resolve
#         to the same Exec). The visible entries stay the repo's own
#         hand-files: orca-slicer.desktop (000623, stable
#         ~/.nix-profile paths) and Neovim.desktop (000319, wraps
#         nvim in ghostty; the packaged one rides Terminal=true,
#         which Wayland launchers handle badly). Quickshell's
#         DesktopEntries follows the XDG spec -- ID-keyed with
#         XDG_DATA_HOME winning, NoDisplay filtered -- so one
#         shadow per ID is the whole fix. The other near-duplicates
#         (ledger-live, chromium-browser, rpi-imager) are same-ID
#         pairs where ~/.local already wins: single entries, no
#         action. Two shadows, one migration: the concern is the
#         launcher's listing surface, not either app.
# Gate:    the launcher lists OrcaSlicer and Neovim exactly once
#          each, and both still launch.

[[ -n "${_COMMON_LOADED:-}" ]] || source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

section "launcher-dedupe"

link_file "$DOTFILES_HOME/.local/share/applications/com.orcaslicer.OrcaSlicer.desktop" \
  "$HOME/.local/share/applications/com.orcaslicer.OrcaSlicer.desktop"
link_file "$DOTFILES_HOME/.local/share/applications/org.neovim.nvim.desktop" \
  "$HOME/.local/share/applications/org.neovim.nvim.desktop"
if command -v update-desktop-database &>/dev/null; then
  update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true
fi

ok "launcher-dedupe"
