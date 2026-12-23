# 000593-launcher-dedupe.sh -- one launcher entry per visible app
# Installs: --
# Links:    ~/.local/share/applications/org.neovim.nvim.desktop
# Note: A NoDisplay=true SHADOW of pacman's nvim desktop file --
#         XDG_DATA_HOME outranks /usr/share, so the packaged copy
#         stops LISTING while keeping its function (the text/plain
#         mime default resolves to the same Exec). The visible entry
#         stays the repo's own Neovim.desktop (000319, wraps nvim in
#         ghostty; the packaged one rides Terminal=true, which
#         Wayland launchers handle badly). Quickshell's
#         DesktopEntries follows the XDG spec -- ID-keyed with
#         XDG_DATA_HOME winning, NoDisplay filtered -- so one
#         shadow per ID is the whole fix. The other
#         near-duplicates (ledger-live, chromium-browser,
#         rpi-imager) are same-ID pairs where ~/.local already
#         wins: single entries, no action. The orca-slicer shadow
#         this migration first carried left the tree with the nix
#         build's retirement (the flatpak move-back, 2026-12-23):
#         the flatpak exports the same desktop ID the shadow was
#         hiding, so it would have blanked the launcher entry.
# Gate:    the launcher lists Neovim exactly once, and it launches.

[[ -n "${_COMMON_LOADED:-}" ]] || source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

section "launcher-dedupe"

link_file "$DOTFILES_HOME/.local/share/applications/org.neovim.nvim.desktop" \
  "$HOME/.local/share/applications/org.neovim.nvim.desktop"
if command -v update-desktop-database &>/dev/null; then
  update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true
fi

ok "launcher-dedupe"
