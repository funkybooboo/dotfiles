# 000611-usbguard-notifier.sh -- USBGuard notification leg (fleet lockdown block)
# Installs: usbguard-notifier via the NIX tier (upstream USBGuard has NO
#            GUI -- the official Qt applet was removed years ago; the
#            ArchWiki's substitutes, usbguard-qt and usbguard-notifier,
#            are AUR-only, which the tier policy excludes; nixpkgs
#            carries usbguard-notifier 0.1.1, maintained and free)
# Links:    ~/.config/systemd/user/usbguard-notifier.service,
#           ~/.config/fish/functions/usb.fish
# Enables:  usbguard-notifier.service (user unit, starts at login with
#           the graphical session)
# Note: the notifier watches the SYSTEM usbguard daemon (000608) over its
#       IPC socket -- wheel is in IPCAllowedGroups, so no sudo anywhere
#       in this leg -- and turns device events into desktop
#       notifications through the session's notification daemon
#       (quickshell hosts them). A blocked device becomes a pop-up
#       instead of a journal line.
# Note: the fish function `usb` is the whole CLI workflow in one word:
#       lists devices, names the blocked ones, prints the approve command.
# Gate: plug in a NEW usb device -> a notification pops -> `usb` shows
#       it blocked -> `usbguard allow-device <id> --permanent` blesses
#       it -> another notification confirms.

[[ -n "${_COMMON_LOADED:-}" ]] || source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

section "usbguard-notifier"

install_nix .#usbguard-notifier

link_file "$DOTFILES_HOME/.config/systemd/user/usbguard-notifier.service" \
  "$HOME/.config/systemd/user/usbguard-notifier.service"
link_file "$DOTFILES_HOME/.config/fish/functions/usb.fish" \
  "$HOME/.config/fish/functions/usb.fish"

enable_user_service "usbguard-notifier.service"

ok "usbguard-notifier"
