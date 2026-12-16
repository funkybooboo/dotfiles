# 000612-security-dashboard.sh -- the `sec` one-screen security snapshot
# Installs: --
# Links:    ~/.local/bin/sec
# Enables:  --
# Note: `sec` prints the whole lockdown posture in one screen, UNPRIVILEGED
#       by design -- checks needing root move to the footer as hints, so it
#       never prompts and works over ssh. Covers: kernel + Secure Boot
#       status, the sysctl pins, ufw, usbguard (+ notifier), opensnitch,
#       auditd, the aide timer, the rkhunter timer, the ntfy alert leg.
#       Exit status: 0 all green, 1 something down, 2 unknown state -- so
#       it is scriptable later (a bar module or a timer can consume it).
# Note: fail-soft everywhere -- a component not yet installed reports as
#       absent instead of erroring, so the same script works mid-migrate on
#       a fresh machine.

[[ -n "${_COMMON_LOADED:-}" ]] || source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

section "security dashboard"

link_file "$DOTFILES_HOME/.local/bin/sec" "$HOME/.local/bin/sec"

if "$HOME/.local/bin/sec" >/dev/null 2>&1; then
  ok "sec snapshot runs clean (exit 0)"
else
  # Exit 1/2 is not a deployment failure -- it is the snapshot honestly
  # reporting state. Only an inability to execute at all is fatal-ish.
  if command -v "$HOME/.local/bin/sec" >/dev/null 2>&1; then
    ok "sec snapshot runs (exit reflects live state, as designed)"
  else
    warn "sec is not executable"
    _add_warning "sec: linked but not executable -- check the git file mode"
  fi
fi
