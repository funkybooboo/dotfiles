# 000620-usbguard-gui.sh -- USBGuardGUI: THE decision surface (DEB-9 v1)
# Installs: usbguard-gui BUILT FROM PINNED SOURCE (the git submodule
#            sources/USBGuardGUI at the fork's opensnitch tip -- the
#            v1 pin move, 2026-12-28: fork 9034aab, audited as this
#            project's own nine commits on a clean upstream base,
#            the ONE move the drift gate waited for; setup.sh's 10b
#            roll still EXEMPTS the pin) via mise cargo, the 000540
#            pattern: `cargo install --path . --locked --root
#            ~/.local` (stamp-based rebuild on pin moves)
# Deploys:  ~/.local/share/icons/hicolor/.../io.github.onyks_os.UsbguardGui*.svg
#            (the symbolic's ink lightened for the dark bar) and the
#            compiled GSettings schema, both copied from the pinned
#            checkout so a pin move refreshes them with the rebuild
# Links:    ~/.local/share/applications/io.github.onyks_os.UsbguardGui.desktop
#           (the manager window, launched on demand)
#           ~/.config/autostart/io.github.onyks_os.UsbguardGui.desktop
#           (RESIDENT: --background at login, so the popup exists
#           before the first insert. Byte-identical to the app's own
#           autostart entry, src/ui/autostart.rs, so the preferences
#           toggle and this file can never drift apart -- toggling
#           OFF in preferences removes only the link)
# Enables:  usbguard-dbus.service (SYSTEM unit, sudo -- the one new
#            root daemon; the popup's dispatch rides the same
#            polkit-checked path as the manager window)
# Disables: usbguard-gui.service (the old tray-daemon shape, dead)
#           and usbguard-prompt.service -- the retired QML panel;
#           000619 sweeps the panel legs before this migration runs
# Note:    the decision surface is the fork's OWN popup: undecorated
#           and floating (the Hyprland windowrule, windows.lua),
#           three explicit choices plus Not now, no preselected
#           default, HID confirmation, hold-until-unlock, and prompts
#           only for UNDECIDED devices -- a rule-governed replug
#           stays silent. The fork REMOVED the notification decision
#           path: there is no notify-inserted key to turn off, and
#           no migration ever needs to again.
# Note:    polkit: the fork ships a passwordless rule
#           (root/etc/polkit-1/rules.d/70-usbguard-gui.rules --
#           local active wheel, mutations YES). The operator's
#           explicit OpenSnitch-parity directive, on the record in
#           DEB-9: the retired panel already decided passwordlessly
#           via wheel IPC (000608/000611), so the blast radius does
#           not grow. Migrations never run privileged: hand-install
#           once with `sudo cp ~/dotfiles/root/etc/polkit-1/rules.d/
#           70-usbguard-gui.rules /etc/polkit-1/rules.d/` -- without
#           it the popup still works, but every decision costs a
#           hyprpolkitagent password.
# Gate:     usbguard-gui --diagnose reports connected; an undecided
#           insert presents the floating popup and a click closes
#           it; a rule-governed replug is silent; the popup survives
#           a reboot (the autostart entry, resident).

[[ -n "${_COMMON_LOADED:-}" ]] || source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

section "usbguard-gui"

# --- the system dbus bridge (sudo; every GUI path to the daemon) -------------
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

# --- the manager window: launcher entry, on demand ---------------------------
link_file "$DOTFILES_HOME/.local/share/applications/io.github.onyks_os.UsbguardGui.desktop" \
  "$HOME/.local/share/applications/io.github.onyks_os.UsbguardGui.desktop"
if command -v update-desktop-database &>/dev/null; then
  update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true
fi

# --- resident at login: the popup must exist before the first insert --------
# Byte-identical to the app's own entry (src/ui/autostart.rs): if the
# preferences toggle ever rewrites it, the content cannot drift. The
# entry starts the GUI hidden (--background); the resident popup, tray
# and manager all come up with the session.
link_file "$DOTFILES_HOME/.config/autostart/io.github.onyks_os.UsbguardGui.desktop" \
  "$HOME/.config/autostart/io.github.onyks_os.UsbguardGui.desktop"

# --- the shapes this migration buries ----------------------------------------
# The old tray-daemon unit shape (DEB-8's first attempt): dead. The
# quickshell panel (000619) is swept by its own superseded shape.
disable_user_service "usbguard-gui.service"
unlink_stale "$HOME/.config/systemd/user/usbguard-gui.service"

ok "usbguard-gui"
