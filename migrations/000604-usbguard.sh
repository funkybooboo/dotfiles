# 000604-usbguard.sh -- USBGuard device authorization (fleet lockdown block)
# Installs: usbguard
# Deploys: /etc/usbguard/usbguard-daemon.conf
# Generates: /etc/usbguard/rules.conf (NOT tracked -- machine-specific
#            device hashes that evolve with the operator's --permanent
#            approvals; the reproducible part is this generator + the
#            tracked daemon conf)
# Enables: usbguard.service
# Note: ORDER IS THE SAFETY. The policy is generated from every device
#       currently attached BEFORE the service starts, so the first enable
#       blocks nothing the operator uses. Everything must be plugged in
#       at generation time (the WD19 dock chain, keyboard, tablet,
#       scanner, fingerprint reader, ethernet); a device that is not will
#       show as blocked later and needs one:
#         usbguard allow-device <id> --permanent
# Note: re-runs never overwrite an existing rules.conf -- the operator's
#       curated policy always wins over regeneration.
# Note: the rescue hatch, if a policy ever blocks the console devices:
#       systemd.mask=usbguard-daemon.service on the kernel cmdline boots
#       with the daemon inert; fix rules.conf, reboot.

[[ -n "${_COMMON_LOADED:-}" ]] || source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

section "usbguard"

install_pacman usbguard

# The daemon conf first: it names the rules file the daemon will load.
deploy_etc_file "$DOTFILES_ROOT_ETC/usbguard/usbguard-daemon.conf" \
  "/etc/usbguard/usbguard-daemon.conf" 600

# Generate the initial policy from everything currently attached -- ONCE.
# The redirect runs inside a root shell (sudo sh -c) so the file is
# root-owned: a user-writable policy file that a root daemon reads would
# be a privilege-escalation surface.
if sudo test -f /etc/usbguard/rules.conf; then
  skip "/etc/usbguard/rules.conf (already present -- curated policy wins)"
else
  if sudo sh -c 'usbguard generate-policy > /etc/usbguard/rules.conf'; then
    sudo chmod 600 /etc/usbguard/rules.conf
    # Non-empty sanity check: an empty policy would block EVERYTHING on
    # the first daemon start -- refuse to enable on an empty file. wc is
    # run via sudo directly (no shell redirect: the caller redirect runs
    # as the unprivileged user and dies on the root-only 600 file).
    _pol_lines=$(sudo wc -l /etc/usbguard/rules.conf 2>/dev/null | awk '{print $1}' || echo 0)
    if (( _pol_lines > 0 )); then
      ok "policy generated (${_pol_lines} lines) from attached devices"
    else
      sudo rm -f /etc/usbguard/rules.conf
      warn "generated policy is empty -- NOT enabling usbguard"
      _add_warning "usbguard: generated policy empty; service not enabled"
    fi
  else
    warn "usbguard generate-policy failed -- service not enabled"
    _add_warning "usbguard: policy generation failed; service not enabled"
  fi
fi

# Enable only when a policy exists (the guards above may have refused).
if sudo test -f /etc/usbguard/rules.conf; then
  enable_system_service "usbguard.service"

  # First-run verification, non-fatal: every attached device should be
  # allowed under the fresh policy. list-devices prints "<id>: <target>".
  if sudo systemctl is-active --quiet usbguard.service; then
    _denied=$(sudo usbguard list-devices 2>/dev/null | grep -c ": block" || true)
    if (( _denied > 0 )); then
      warn "${_denied} attached device(s) not allowed by the fresh policy:"
      sudo usbguard list-devices 2>/dev/null | grep ": block" | sed 's/^/    /'
      _add_warning "usbguard: ${_denied} attached device(s) blocked; approve with 'usbguard allow-device <id> --permanent'"
    else
      ok "all attached devices allowed by the policy"
    fi
  fi
fi
