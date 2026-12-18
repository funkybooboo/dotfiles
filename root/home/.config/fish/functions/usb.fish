function usb --description "USBGuard: list devices, show what is blocked and how to approve it"
    # The CLI review path (000611 born it, 000619/000620 keep it): the
    # quickshell panel owns insert decisions, the USBGuardGUI manager
    # window (launcher -> USBGuardGUI) owns policy editing; this
    # remains the review-and-type fallback over the wheel IPC -- no
    # sudo, same as ever.
    usbguard list-devices

    set -l blocked (usbguard list-devices | grep ': block' | cut -d: -f1 | string trim)
    if test -n "$blocked"
        echo
        echo "blocked device id(s): $blocked"
        echo "approve permanently: usbguard allow-device <id> --permanent"
    end
end
