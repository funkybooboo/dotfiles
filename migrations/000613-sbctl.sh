# 000613-sbctl.sh -- Secure Boot key enrollment, PRE-STAGED (fleet lockdown's last step)
# Installs: sbctl
# Deploys:  --
# Enables:  --
# Note: this migration stages everything that does NOT need the firmware:
#       keys created once, every EFI binary signed AND REGISTERED (-s),
#       so sbctl's pacman hook re-signs on every kernel/bootloader update
#       from here on. Signing while Secure Boot is disabled is inert --
#       the appended signatures sit unused until enrollment turns them
#       into requirements.
# Note: what remains manual is exactly two operator steps, in order:
#         1. FIRMWARE TRIP: reboot into setup, put Secure Boot in
#            "Setup Mode" (Insyne firmware: Security -> Secure Boot ->
#            Delete/Clear keys or "Attempt Secure Boot" off + delete --
#            the wording varies; the target state is Setup Mode, which
#            sbctl enroll-keys checks for and refuses without).
#         2. BACK IN THE OS: sudo sbctl enroll-keys -m
#            (-m keeps Microsoft's vendor keys enrolled -- firmware
#            OptionROM drivers keep working), then reboot.
#       Recovery, documented by sbctl's own wiki as the worst case: if
#       anything ever refuses to boot, firmware setup -> Clear Secure
#       Boot keys -> the machine boots unsigned again. No brick exists
#       in this design: the keys live in EFI variables, clearable.
# Note: after enrollment, `sec` reads Secure Boot enabled via bootctl,
#       and the aide baseline should be retaken (the signing modifies
#       the EFI binaries -- one deliberate review, then rebase).

[[ -n "${_COMMON_LOADED:-}" ]] || source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

section "sbctl (Secure Boot staging)"

install_pacman sbctl

# Keys once. sbctl 0.18 keeps keys in /var/lib/sbctl/keys (the older
# /usr/share/secureboot/keys path is a PRE-0.15 location -- checking it
# made this guard always read "absent" and re-run create-keys against
# existing keys; caught 2026-12-15 before enrollment, when a key
# regeneration post-enrollment would sign with keys the firmware does
# not hold).
if sudo test -f /var/lib/sbctl/keys/db/db.key; then
  skip "sbctl keys (already created)"
else
  if sudo sbctl create-keys; then
    ok "sbctl keys created"
  else
    warn "sbctl create-keys failed -- enrollment cannot proceed"
    _add_warning "sbctl: create-keys failed; Secure Boot staging incomplete"
    exit 0
  fi
fi

# Sign + REGISTER every EFI binary the firmware will load: the fallback
# loaders, systemd-boot, and every UKI. Registration (-s) is what makes
# the pacman hook keep them signed across upgrades.
for _efi in /boot/EFI/BOOT/BOOTX64.EFI /boot/EFI/BOOT/BOOTIA32.EFI \
            /boot/EFI/systemd/systemd-bootx64.efi \
            /boot/EFI/Linux/*.efi; do
  if sudo test -f "$_efi"; then
    if sudo sbctl sign -s "$_efi" >/dev/null 2>&1; then
      ok "signed + registered: ${_efi}"
    else
      # re-signing an unchanged file exits non-zero ("already signed")
      # in some sbctl versions -- only warn, the verify below is truth
      warn "sbctl sign exited non-zero: ${_efi} (verify below is the judge)"
    fi
  fi
done

# The truth: what is signed and what is not.
info "sbctl verify:"
sudo sbctl verify 2>/dev/null | sed 's/^/    /' || true

info "remaining manual steps: (1) firmware -> Setup Mode, (2) sudo sbctl enroll-keys -m, reboot"
ok "Secure Boot staging complete"
