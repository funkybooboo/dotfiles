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
#         1. Verify with: sbctl verify (every line green before enrolling)
#         2. Enroll: sbctl enroll-keys -m
#            (-m keeps Microsoft's vendor keys enrolled -- firmware
#            OptionROM drivers keep working), then reboot.
#       If the firmware is NOT already in setup mode, enrollment
#            refuses and says so; then one firmware trip is needed:
#            reboot into setup, Security -> Secure Boot -> enter Setup
#            Mode (delete/clear keys), boot back, re-run enroll.
#       Recovery, documented by sbctl's own wiki as the worst case: if
#       anything ever refuses to boot, firmware setup -> Clear Secure
#       Boot keys -> the machine boots unsigned again. No brick exists
#       in this design: the keys live in EFI variables, clearable.
# Note: after enrollment, `sec` reads Secure Boot enabled via bootctl,
#       and the aide baseline should be retaken (the signing modifies
#       the EFI binaries -- one deliberate review, then rebase).
# Note: THE GLOB TRAP (caught live 2026-12-15): /boot is root-only, so
#       a glob like /boot/EFI/Linux/*.efi expands in THIS unprivileged
#       shell and matches NOTHING -- the literal fallback-loader paths
#       signed fine while the UKIs (the actual boot entries!) silently
#       skipped, and sbctl verify caught it one step before enrollment
#       would have made the machine unbootable in Secure Boot mode.
#       Globs under root-only directories must expand as root.
# Note: THE MISSING-FILE TRAP (caught live 2026-12-15, one fix later):
#       ls exits non-zero when ANY listed path is absent -- this
#       machine has no /boot/EFI/systemd/systemd-bootx64.efi (its
#       bootloader lives at the fallback path BOOTX64.EFI), and that
#       one absent path killed the migration silently right after the
#       keys-skip under the runner's error-exit behavior. File listings
#       must tolerate absent paths.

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
# loaders (this machine's bootloader IS the fallback path), every UKI,
# and the raw kernels (the latter only matter if a type-#1 entry ever
# boots them, but signing silences verify and costs nothing).
# Registration (-s) is what makes the pacman hook keep them signed
# across upgrades.
_efi_list="$(mktemp)"
sudo sh -c 'ls /boot/EFI/BOOT/BOOTX64.EFI /boot/EFI/BOOT/BOOTIA32.EFI \
            /boot/EFI/systemd/systemd-bootx64.efi /boot/EFI/Linux/*.efi \
            /boot/vmlinuz-* 2>/dev/null || true' >"$_efi_list"
while IFS= read -r _efi; do
  [[ -z "$_efi" ]] && continue
  if sudo sbctl sign -s "$_efi" >/dev/null 2>&1; then
    ok "signed + registered: ${_efi}"
  else
    # re-signing an unchanged file can exit non-zero ("already signed")
    # in some sbctl versions -- only warn, the verify below is truth
    warn "sbctl sign exited non-zero: ${_efi} (verify below is the judge)"
  fi
done <"$_efi_list"
rm -f "$_efi_list"

# The truth: what is signed and what is not.
info "sbctl verify:"
sudo sbctl verify 2>/dev/null | sed 's/^/    /' || true

_unsigned=$(sudo sbctl verify 2>/dev/null | grep -c 'is not signed' || true)
if [[ "${_unsigned:-0}" -eq 0 ]]; then
  ok "every boot-critical EFI binary signed"
else
  warn "${_unsigned} file(s) unsigned -- DO NOT enroll until green"
  _add_warning "sbctl: ${_unsigned} boot file(s) unsigned; enrollment blocked until verify is clean"
fi

info "next: sbctl verify all green, then: sbctl enroll-keys -m, reboot"
ok "Secure Boot staging complete"
