# 000592-thunar-archive.sh -- Thunar's archive context menu (DEB-11 leg one)
# Installs: thunar-archive-plugin xarchiver
# Links:    --
# Note: The right-click Extract entries come from thunar-archive-plugin,
#         which 000554's thunar never carried -- and the plugin is INERT
#         without a GUI backend it recognizes (file-roller, engrampa,
#         ark, xarchiver); the CLI tools (unzip, 7z, bsdtar) don't count,
#         which is how this machine ran until now. xarchiver over
#         file-roller: tier 1 pacman, the lightest GTK frontend, and on
#         the plugin's known-backend list; file-roller drags in GNOME
#         deps. Thunar loads plugins at startup only -- a RUNNING
#         instance needs `thunar -q` (or a re-login) before the entries
#         attach; the migration does not kill the operator's file
#         manager mid-run.
# Gate:    right-click a .zip in Thunar shows Extract Here, and it
#          extracts in place.

[[ -n "${_COMMON_LOADED:-}" ]] || source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

section "thunar-archive"

install_pacman thunar-archive-plugin xarchiver

ok "thunar-archive"
