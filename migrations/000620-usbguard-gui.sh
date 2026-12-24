# 000620-usbguard-gui.sh -- USBGuardGUI as the on-demand manager (DEB-8)
# Installs: usbguard-gui BUILT FROM PINNED SOURCE (the git submodule
#            sources/USBGuardGUI at tag v0.2.1, 9cbfd215 -- audited:
#            zero process spawns, zero network code, zero unsafe, no
#            HTTP-client crate, dev-only build.rs; the pin moves ONLY
#            after commit audit, which is why setup.sh's 10b roll
#            EXEMPTS it) via mise cargo, the 000540 pattern:
#            `cargo install --path . --locked --root ~/.local`
#            (stamp-based rebuild on pin moves)
# Deploys:  ~/.local/share/icons/hicolor/.../io.github.onyks_os.UsbguardGui*.svg
#            and the compiled GSettings schema, both copied from the
#            pinned checkout so a pin move refreshes them with the
#            rebuild
# Links:    ~/.local/share/applications/io.github.onyks_os.UsbguardGui.desktop
#           (the manager window, launched on demand from the launcher)
#           plus the RESTORED decision legs of 000619 (see below)
# Enables:  usbguard-dbus.service (SYSTEM unit, sudo -- the one new
#            root daemon; the manager window's only path to the
#            daemon)
#           usbguard-prompt.service (user unit -- RESTORED: the
#            quickshell centered panel is the decision surface again)
# Disables: usbguard-gui.service -- the GUI is NOT a tray daemon. The
#            operator drove both shapes live and chose the split: our
#            panel owns the insert decision, the GUI owns management
#            (device list, policy editor) as a window opened on
#            demand. Its insert announcements are off for the same
#            reason (notify-inserted=false): two decision surfaces
#            would double-pop every insert.
# Note:    polkit stays at the password-per-change DEFAULT -- the
#            project's convenience rule ships as documentation only
#            and is deliberately NOT installed; hyprpolkitagent (in
#            the session) answers the manager window's prompts. The
#            panel's own decisions ride the wheel IPC as ever
#            (000608/000611), passwordless.
# Note:    the retired-then-restored 000619 legs: DEB-8 first retired
#            them (commit dd163ac), the live comparison changed the
#            operator's mind within the hour, and this migration's
#            final shape restores them verbatim from 4537c8f. The
#            lesson is on the record: adopt for the management
#            surface, keep what the operator has already approved
#            for decisions.
# Gate:     usbguard-gui --diagnose reports connected; the manager
#            window (launcher -> USBGuardGUI) lists devices and
#            edits policy through the polkit prompt; a blocked insert
#            opens the quickshell PANEL; and the full production
#            decision -- the Nano's permanent rule removed by hand,
#            replug lands blocked, the panel opens, "Allow
#            permanently" writes the rule back.

[[ -n "${_COMMON_LOADED:-}" ]] || source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

section "usbguard-gui"

# --- the system dbus bridge (sudo; the manager's only path to the daemon) ----
enable_system_service "usbguard-dbus.service"

# --- build from the pinned source (the 000540 pattern) -----------------------
if ! command -v cargo &>/dev/null; then
  warn "cargo not found -- run the mise migration (000202) first"
  _add_warning "cargo not installed; cannot build usbguard-gui"
elif ! source_ready USBGuardGUI; then
  warn "sources/USBGuardGUI not populated -- run preflight/setup.sh"
  _add_warning "usbguard-gui source missing; cannot build"
elif ! source_built_current USBGuardGUI "$HOME/.local/bin/usbguard-gui"; then
  info "building + installing usbguard-gui (cargo install --path . --locked)..."
  # Streamed live, not captured: a silent long wait reads as a hang
  # (the 000240 lesson). Non-fatal on failure -- the GUI is a surface,
  # the boundary itself (usbguard-daemon) never depended on it.
  if (cd "$DOTFILES_SOURCES/USBGuardGUI" \
      && cargo install --path . --locked --root "$HOME/.local" --force \
        2>&1 | tail -20); then
    source_mark_built USBGuardGUI
    ok "built + installed usbguard-gui from the pinned source"
  else
    warn "cargo install failed for usbguard-gui"
    _add_warning "usbguard-gui build failed; the binary may be stale or missing"
  fi
else
  skip "usbguard-gui (built from the pinned sources/USBGuardGUI)"
fi

# --- icons + GSettings schema, copied from the pinned checkout ----------------
# cargo install installs only the binary; the data/ files come from the
# same pinned source, so an audited pin move refreshes them too.
# BOTH dirs: the tray's StatusNotifierItem advertises the SYMBOLIC icon
# by name (tray.rs icon_name), so the symbolic must exist user-side or
# the theme lookup misses it. Observed live 2026-12-24 during the DEB-9
# drive: symbolic missing -> generic placeholder in the tray even with
# the 0.4.0 IconPixmap fallback populated on the bus.
for _sub in scalable symbolic; do
  _icon_dir="$HOME/.local/share/icons/hicolor/$_sub/apps"
  mkdir -p "$_icon_dir"
  for _f in "$DOTFILES_SOURCES/USBGuardGUI/data/icons/hicolor/$_sub/apps/"*.svg; do
    [[ -f "$_f" ]] && cp "$_f" "$_icon_dir/" && ok "icon[$_sub]: $(basename "$_f")"
  done
done

# The tray's IconName is the SYMBOLIC icon, which GNOME and KDE recolor
# through their themes. quickshell (this machine's shell) renders it RAW,
# so upstream's #222222 ink is invisible on the dark bar. Lighten the
# DEPLOYED copy to the gray a recoloring theme would have produced
# (#bebebe). Idempotent: a pin-move re-copy restores the pristine file
# and this re-lightens it. Verified live 2026-12-24: #222222 invisible,
# #bebebe renders. (Upstream context: onyks-os/USBGuardGUI issue #86.)
_icon_symbolic="$HOME/.local/share/icons/hicolor/symbolic/apps/io.github.onyks_os.UsbguardGui-symbolic.svg"
if [[ -f "$_icon_symbolic" ]]; then
  sed -i 's/fill="#222222"/fill="#bebebe"/' "$_icon_symbolic" \
    && ok "symbolic ink lightened for the dark bar"
fi

_schema_dir="$HOME/.local/share/glib-2.0/schemas"
mkdir -p "$_schema_dir"
for _f in "$DOTFILES_SOURCES/USBGuardGUI/data/"*.gschema.xml; do
  [[ -f "$_f" ]] && cp "$_f" "$_schema_dir/" && ok "schema: $(basename "$_f")"
done
if command -v glib-compile-schemas &>/dev/null; then
  glib-compile-schemas "$_schema_dir" 2>/dev/null \
    && ok "GSettings schemas compiled" \
    || _add_warning "glib-compile-schemas failed; the GUI falls back to defaults"
else
  _add_warning "glib-compile-schemas missing; the GUI falls back to defaults"
fi

# --- the GUI never announces inserts: the panel owns the decision -------------
# notify-inserted defaults to true upstream, which would double-pop
# against the quickshell panel on every blocked insert. Off, idempotent;
# absent gsettings/glib is non-fatal (the setting lives in the GUI's
# own preferences window as the manual fallback).
if command -v gsettings &>/dev/null \
   && gsettings get io.github.onyks_os.UsbguardGui notify-inserted 2>/dev/null | grep -q false; then
  skip "notify-inserted (already false)"
elif command -v gsettings &>/dev/null \
   && gsettings set io.github.onyks_os.UsbguardGui notify-inserted false; then
  ok "GSettings: notify-inserted=false (the panel owns insert decisions)"
else
  _add_warning "could not set notify-inserted=false; GUI announcements may double-pop"
fi

# --- the manager window: launcher entry, on demand, NO autostart --------------
link_file "$DOTFILES_HOME/.local/share/applications/io.github.onyks_os.UsbguardGui.desktop" \
  "$HOME/.local/share/applications/io.github.onyks_os.UsbguardGui.desktop"
if command -v update-desktop-database &>/dev/null; then
  update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true
fi

# The autostart leg of DEB-8's first shape: retired with it. If an
# earlier run enabled it, this disables it; the unit file is gone from
# the repo, and the stale live link (if any) is swept.
disable_user_service "usbguard-gui.service"
unlink_stale "$HOME/.config/systemd/user/usbguard-gui.service"

# --- the RESTORED decision legs (000619, verbatim from 4537c8f) ---------------
# usbguard watch --exec spawns the handler per event; a blocked insert
# rides the spool file to the shell's centered panel via the no-arg
# `qs ipc call usbguard drain` (the 0.3.2 CLI traps, docs/operator/
# hyprland.md). The QML files are explicitly linked here -- a link_
# tree'd dir does not pick up files added after its own migration ran.
link_file "$DOTFILES_HOME/.local/bin/usbguard-prompt" \
  "$HOME/.local/bin/usbguard-prompt"
link_file "$DOTFILES_HOME/.config/systemd/user/usbguard-prompt.service" \
  "$HOME/.config/systemd/user/usbguard-prompt.service"
link_file "$DOTFILES_HOME/.config/quickshell/Usbguard.qml" \
  "$HOME/.config/quickshell/Usbguard.qml"
link_file "$DOTFILES_HOME/.config/quickshell/UsbguardPrompt.qml" \
  "$HOME/.config/quickshell/UsbguardPrompt.qml"
enable_user_service "usbguard-prompt.service"

ok "usbguard-gui"
