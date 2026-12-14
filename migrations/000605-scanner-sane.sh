# 000605-scanner-sane.sh -- Canon CanoScan LiDE 300 scanner support
# Installs: sane, simple-scan
# Links:    --
# Enables:  --
# Note: one piece of hardware = one migration, and for the LiDE 300 the
#       whole stack is two pacman packages. `sane` is the backend set and
#       ships the `pixma` backend, which covers both the LiDE 300
#       (USB 04a9:1913) and the LiDE 400 (:1912) -- no vendor driver
#       download exists for this scanner on Linux, pixma is the only
#       path. `simple-scan` is the GNOME GUI ("Document Scanner"), the
#       multi-page feed this workflow needs: the paper gets scanned,
#       saved as PDF, and dropped into the homelab paperless-ngx
#       consume folder -- paperless runs its own OCR server-side
#       (tesseract in the container), so no local OCR stack
#       (gscan2pdf/tesseract/unpaper) is installed; it can be added
#       later as its own migration if offline OCR is ever wanted.
#       Access control needs no group edits: sane's udev rules tag the
#       device with uaccess, so the logged-in seat session gets the
#       device node automatically -- adding $USER to `lp`/`scanner` is
#       only needed for headless/ssh scanning, not the desktop path.
#       First-use checklist, not part of the migration: plug in, check
#       `lsusb` for 04a9:1913, then `scanimage -L` must show a
#       `pixma:04A9:1913` line BEFORE opening any GUI (if scanimage
#       lists nothing, no frontend will see it either -- on a USB-C-only
#       machine suspect the Mini-B adapter first). In Document Scanner
#       set resolution to 300 dpi before the first scan: the 150 dpi
#       default looks fine on screen and is useless for paperless OCR
#       of small print.

[[ -n "${_COMMON_LOADED:-}" ]] || source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

section "scanner-sane"

# Backend stack (pixma driver + udev uaccess rules) and the GUI frontend.
install_pacman sane simple-scan

ok "scanner-sane"
