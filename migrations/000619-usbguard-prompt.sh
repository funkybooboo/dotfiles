# 000619-usbguard-prompt.sh -- actionable USBGuard prompts (DEB-7)
# Links:    ~/.local/bin/usbguard-prompt (the event handler: parses the
#            watch env; a blocked insert rides a spool file to the
#            shell's CENTERED decision panel -- its own system, not a
#            notification; banners for allowed inserts and removals
#            stay in the notification layer; the toast is the
#            dead-shell fallback)
#           ~/.config/systemd/user/usbguard-prompt.service (the
#            watcher: `usbguard watch --wait --exec` spawns the
#            handler per IPC event, so a pending decision never
#            queues later events)
# QML:      root/home/.config/quickshell/{Usbguard,UsbguardPrompt}.qml
#           + the Overlays/shell.qml wiring -- the link_tree'd
#           quickshell dir needs no migration for new files, but each
#           machine must symlink them into the live tree and restart
#           quickshell (the "X is not a type" trap, hyprland.md)
# Enables:  usbguard-prompt.service (user unit, starts with the
#            graphical session)
# Retires:  usbguard-notifier (000611) -- the passive banner leg.
#            The new daemon owns the banners too, so keeping the old
#            notifier would double-pop every event. disable_user_service
#            + remove_nix + unlink_stale the retired unit file (its
#            repo source is deleted with this change). The `usb` fish
#            function STAYS: the CLI remains the fallback path.
# Note:    the 0.3.2 qs CLI cannot pass string args to an IpcHandler
#            function (the parser never creates the slot -- int params
#            parse fine; upstream's callJson PR exists for this), and a
#            function named "show" collides with the ipc show
#            subcommand and routes to metadata printing. Hence: the
#            request rides a spool file (atomic tmp+mv) and the call
#            is the argument-less `usbguard drain`. hyprland.md holds
#            both traps.
# Note:    default-deny is untouched by design: a dismissed or ignored
#            panel leaves the device blocked; Esc, Enter and a scrim
#            click all decide "keep"; only an explicit Allow button
#            ever allows, and the panel shows name, vendor:product and
#            serial so the click is a decision. Boot-time Present events
#            (one per connected device) and Update churn are silent.
# Gate:     VERIFIED LIVE 2026-12-18, all three steps: fake-env blocked
#            insert -> panel -> keep blocked (no policy change);
#            Nano replug -> removed + allowed banners; Nano's permanent
#            rule removed by hand -> replug -> real blocked insert ->
#            panel -> "Allow permanently" click -> rule 245 written
#            (same device hash), confirmation banner, device allowed.

[[ -n "${_COMMON_LOADED:-}" ]] || source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

section "usbguard prompt"

# Retire the superseded passive notifier first, so the new daemon is
# the only popup source by the time it starts.
disable_user_service "usbguard-notifier.service"
remove_nix usbguard-notifier
unlink_stale "$HOME/.config/systemd/user/usbguard-notifier.service"

link_file "$DOTFILES_HOME/.local/bin/usbguard-prompt" \
  "$HOME/.local/bin/usbguard-prompt"
link_file "$DOTFILES_HOME/.config/systemd/user/usbguard-prompt.service" \
  "$HOME/.config/systemd/user/usbguard-prompt.service"

enable_user_service "usbguard-prompt.service"

ok "usbguard-prompt"
