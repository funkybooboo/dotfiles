# 000620-usbguard-gui.sh -- USBGuardGUI owns the USB surface (DEB-8)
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
#           ~/.config/systemd/user/usbguard-gui.service
# Enables:  usbguard-gui.service (user unit; --background: tray +
#            insert announcements, window on tray click)
#           usbguard-dbus.service (SYSTEM unit, sudo -- the one new
#            root daemon, unavoidable for a dbus-speaking GUI)
# Retires:  the quickshell decision legs (000619, DEB-7):
#            usbguard-prompt.service + its handler + both QML
#            components; the GUI announces inserts and takes the
#            decisions itself. The `usb` fish function STAYS (the CLI
#            review path works over the same wheel IPC as ever) and
#            the Ledger udev rule (000618) is untouched.
# Note:    polkit stays at the password-per-change DEFAULT -- the
#            project's convenience rule ships as documentation only
#            and is deliberately NOT installed; hyprpolkitagent (already
#            in the session) answers the prompts. Widening who may
#            change USB policy is the operator's decision, not a
#            migration's.
# Note:    after this migration's links land, quickshell needs one
#            restart to drop the retired QML types from its running
#            instance (the bar blinks; the restart discipline is in
#            docs/operator/hyprland.md).
# Gate:     usbguard-gui --diagnose reports connected; the device
#            list shows this machine's devices; the full production
#            decision -- the Nano's permanent rule removed by hand,
#            replug lands blocked, the GUI announces it, Allow goes
#            through the hyprpolkitagent prompt, the rule is written
#            back and the device shows allow.

[[ -n "${_COMMON_LOADED:-}" ]] || source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

section "usbguard-gui"

# --- the system dbus bridge (sudo; the GUI's only path to the daemon) --------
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
_icon_dir="$HOME/.local/share/icons/hicolor/scalable/apps"
mkdir -p "$_icon_dir"
for _f in "$DOTFILES_SOURCES/USBGuardGUI/data/icons/hicolor/scalable/apps/"*.svg; do
  [[ -f "$_f" ]] && cp "$_f" "$_icon_dir/" && ok "icon: $(basename "$_f")"
done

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

# The tray-resident mode is machine state: upstream's default for
# run-in-background is FALSE, and the app then TEARS DOWN its own tray
# registration (src/ui/window.rs: the handle is dropped unless the key
# is true) -- a --background service with no visible entry point.
# Idempotent by nature; absent gsettings/glib falls back to the app's
# own settings window.
if command -v gsettings &>/dev/null \
   && gsettings get io.github.onyks_os.UsbguardGui run-in-background 2>/dev/null | grep -q true; then
  skip "run-in-background (already true)"
elif command -v gsettings &>/dev/null \
   && gsettings set io.github.onyks_os.UsbguardGui run-in-background true; then
  ok "GSettings: run-in-background=true (tray stays resident)"
else
  _add_warning "could not set run-in-background=true; the tray icon may vanish on window close"
fi

# --- launcher entry + session unit ---------------------------------------------
link_file "$DOTFILES_HOME/.local/share/applications/io.github.onyks_os.UsbguardGui.desktop" \
  "$HOME/.local/share/applications/io.github.onyks_os.UsbguardGui.desktop"
link_file "$DOTFILES_HOME/.config/systemd/user/usbguard-gui.service" \
  "$HOME/.config/systemd/user/usbguard-gui.service"
enable_user_service "usbguard-gui.service"
if command -v update-desktop-database &>/dev/null; then
  update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true
fi

# --- retire the quickshell decision legs (000619, superseded) ------------------
disable_user_service "usbguard-prompt.service"
unlink_stale \
  "$HOME/.config/systemd/user/usbguard-prompt.service" \
  "$HOME/.local/bin/usbguard-prompt" \
  "$HOME/.config/quickshell/Usbguard.qml" \
  "$HOME/.config/quickshell/UsbguardPrompt.qml"
rmdir "$HOME/.config/quickshell" 2>/dev/null || true

ok "usbguard-gui"
