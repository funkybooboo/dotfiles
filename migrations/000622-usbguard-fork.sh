# 000622-usbguard-fork.sh -- the USBGuardGUI fork's drift gate (DEB-9)
# Links:    ~/.local/bin/usbguard-fork-drift -- the fork's standing
#            drift report, hand-run before pulling upstream
# Runs:     the drift check once (advisory, non-fatal): the fork's
#            main mirrors upstream (setup.sh 10a), ALL fork work
#            lives on the opensnitch branch, and the sources/
#            USBGuardGUI pin stays audit-gated exactly as 000620
#            set it (the 10b exemption holds)
# Note:    the fork is DEB-9's delivery path after the upstream
#            maintainer declined the owned popup (issue #94,
#            answered 2026-12-25). The operator disagreed -- the
#            decision surface must be owned by the application,
#            the OpenSnitch model -- and said so on the record
#            (the 2026-12-28 comment on #94). The fork's direction,
#            explicit in its FORK.md: the popup becomes the ONLY
#            insert decision surface, the notification decision
#            path is REMOVED (decisions never live in the
#            notification daemon), and prompts fire only for
#            UNDECIDED devices -- rule-governed replugs stay
#            silent. The popup shipped and won the live drive
#            (2026-12-28): the ONE audited pin move landed the same
#            night (fork 9034aab, this project's own nine commits),
#            and the pin discipline stands -- a future lag always
#            means audit-then-move, never a blind bump.
# Gate:     usbguard-fork-drift prints the mirror/upstream ok lines
#            and names any pin lag (deliberate); a second run is
#            identical.

[[ -n "${_COMMON_LOADED:-}" ]] || source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

section "usbguard-fork"

link_file "$DOTFILES_HOME/.local/bin/usbguard-fork-drift" \
  "$HOME/.local/bin/usbguard-fork-drift"

# --- run the report once: advisory, offline-safe --------------------------------
# Real drift (fork behind upstream) warns; the deliberate pin lag
# is information, not a warning -- the script's exit code carries
# the distinction (0 clean or pin-lag-only, 1 drift, 2 no checkout).
# The `|| _rc=$?` arm keeps set -e out of the capture.
_rc=0
_report=$("$HOME/.local/bin/usbguard-fork-drift" 2>&1) || _rc=$?
case $_rc in
  0)
    while IFS= read -r _l; do [[ -n "$_l" ]] && info "fork-drift: $_l"; done <<<"$_report"
    ok "fork drift: clean"
    ;;
  1)
    while IFS= read -r _l; do [[ -n "$_l" ]] && warn "fork-drift: $_l"; done <<<"$_report"
    _add_warning "usbguard fork drift -- the report above names what to sync"
    ;;
  *)
    warn "sources/USBGuardGUI not usable -- run preflight/setup.sh first"
    _add_warning "usbguard fork drift unchecked: no sources/USBGuardGUI checkout"
    ;;
esac

ok "usbguard-fork"
