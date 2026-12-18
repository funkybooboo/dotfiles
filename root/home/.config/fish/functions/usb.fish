function usb --description "USBGuard: list devices, show what is blocked and how to approve it"
    # The CLI review path (000611 born it, 000619 kept it, 000620 keeps it):
    # the GUI (usbguard-gui, the tray item) owns the decisions and the
    # policy editing; this remains the review-and-type fallback over the
    # wheel IPC -- no sudo, same as ever.
    usbguard list-devices

    set -l blocked (usbguard list-devices | grep ': block' | cut -d: -f1 | string trim)
    if test -n "$blocked"
        echo
        echo "blocked device id(s): $blocked"
        echo "approve permanently: usbguard allow-device <id> --permanent"
    end
end
