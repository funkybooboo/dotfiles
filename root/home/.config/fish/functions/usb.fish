function usb --description "USBGuard: list devices, show what is blocked and how to approve it"
    # 000611's convenience surface. usbguard's IPC is open to wheel, so
    # every command here runs without sudo.
    usbguard list-devices

    set -l blocked (usbguard list-devices | grep ': block' | cut -d: -f1 | string trim)
    if test -n "$blocked"
        echo
        echo "blocked device id(s): $blocked"
        echo "approve permanently: usbguard allow-device <id> --permanent"
    end
end
