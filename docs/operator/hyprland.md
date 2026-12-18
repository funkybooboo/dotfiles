# Hyprland (Lua config) reference

For the operator running debbie's graphical session and the agents editing its config.
When you would read it: before touching anything under ~/.config/hypr or the quickshell QML, before restarting quickshell, or when a keybind, drag, tray, or notification misbehaves.

## Config layout (hyprlang -> hyprland.lua, commits 48b0c3c + 199447d)

- ~/.config/hypr/hyprland.lua (entry) + lua/{env,autostart,input,looknfeel,windows,bindings,workspaces}.lua, all symlinked from ~/dotfiles. monitors.lua is MACHINE-LOCAL (nwg-displays output, gitignored, real file). hypridle/hyprlock/hyprpaper/hyprtoolkit/mako .conf files are other programs' configs -- keep their native format.
- Migration 000322 re-link_trees the hypr dir, removes stale .conf symlinks (hyprland.lua is ignored while a hyprland.conf exists), git rm --cached's monitors.lua.

## Config writes auto-reload, and a reload kills drags (2026-11-21)

- Hyprland inotify-watches the config (ConfigWatcher, already in 0.56.2): every write under ~/.config/hypr/ is a FULL config reload, and a reload KILLS any active window drag. hypr-tablet-follow's original 000586 mechanism (rewrite tablet.lua on every focusedmon) made every cross-monitor super+drag die at the boundary from 2026-10-17: crossing fires focusedmon -> file write -> mid-drag reload -> drag dead, often TWICE per crossing (the drag's end refocuses the dragged window, bouncing focusedmon again). NEVER let a daemon/watcher rewrite config files at runtime; nwg-displays regenerating monitors files also reloads -- fine manually, never automate it.
- Runtime config set WITHOUT a reload (the Lua-era `hyprctl keyword` replacement): `hyprctl eval 'hl.config({ input = { tablet = { output = "DP-6" } } })'` -- verified live: option applies, no configreloaded event, drags survive monitor crossings. hypr-tablet-follow now uses this + re-syncs on configreloaded (manual reloads re-apply tablet.lua's stale value; tablet.lua stays as the login-time default).
- Drag pickup geometry: 0.57 added binds:drag_center_window (default true = grabbing a tiled window teleports it so its CENTER hits the cursor at press; 0.56.2 hardcoded the same behavior). This setup sets false in looknfeel.lua: the grab point keeps its relative position; the shrink to 84.89% of the tile size is hardcoded in DragController.cpp. binds:drag_threshold defaults 0 (instant pickup on press).
- Debug recipe that caught the reload storm: systemd-run --user + socat on the socket2 event socket with a timestamp loop + a hyprctl cursorpos/activewindow sampler; configreloaded events + config-dir mtimes name the culprit in one pass.

## Lua API facts (verified against Hyprland 0.56.2 source)

- require uses explicit relative path WITH extension: `require("./lua/env.lua")` -- bare "lua/env" does NOT resolve.
- `hyprctl reload full-reset` flushes the statically-cached config path; plain `reload` reuses it. USE full-reset when switching config formats or when a file-watcher reload got stuck from a momentarily-absent file (manual rm+cp triggers the stuck state; nwg-displays' atomic temp+rename does not).
- Window-rule effects: size/move take a TABLE of two values (string expressions OK, e.g. {"monitor_w * 0.85", "monitor_h * 0.90"}); opacity="0.97 0.9"; suppress_event="maximize"; idle_inhibit="always" (underscore, NOT idleinhibit). Match props: class/title/initial_class/initial_title/tag/xwayland/float/fullscreen/pin.
- Dispatchers: hl.dsp.window.{close,float,resize,center,move,fullscreen,drag,pseudo,pin}({...}); resize({x,y,relative=true}) is additive; move({workspace=,follow=false}) is silent; hl.dsp.focus({direction=}|{workspace=}|{window="address:.."}); hl.dsp.group.{toggle,next,prev}() no-arg; hl.dsp.workspace.toggle_special("name"); hl.dsp.layout("togglesplit"); hl.dsp.exec_cmd(str).
- `hyprctl dispatch '<lua-expr>'` wraps as hl.dispatch(<lua-expr>) -- the arg MUST be a Lua expression. `hyprctl dispatch workspace 4` (legacy multi-word args) is DEAD: wraps as hl.dispatch(workspace 4), a Lua syntax error, and errors are easy to miss because every caller silences output. Workspace switch: `hyprctl dispatch 'hl.dsp.focus({workspace=N})'`. `hyprctl eval '<lua>'` for top-level (hl.monitor etc.). `hyprctl keyword` is GONE in Lua mode; runtime config sets go through `hyprctl eval 'hl.config({ section = { key = value } })'` -- applies with NO reload (see the config-writes section).
- Quickshell 0.3.1's Hyprland.dispatch sends the dead legacy frame too -- Workspaces.qml's click therefore shells out via Quickshell.execDetached(["hyprctl","dispatch","hl.dsp.focus({workspace=N})"]) (same convention as the hypr-* scripts); when a Lua-IPC-speaking quickshell lands in pacman, Hyprland.dispatch can come back. The singleton's usingLua/requestSocketPath/eventSocketPath properties are live probes (verified: event socket + workspaces model work; only the request frame is wrong).

## Quickshell IPC + hot-reload

- Keybind side: bare `quickshell ipc call shell <fn>` works (Hyprland's exec PATH has /usr/bin; only ~/.local/bin needs absolute paths).
- THE 0.3.2 CALL PARSER CANNOT PASS STRING ARGS (000619): an IpcHandler
  function with a string param registers and introspects fine, but the
  CLI never creates the argument slot -- `qs ipc call target fn hello`
  dies with "The following argument was not expected" while int params
  (`volume 5`) parse. Upstream's callJson PR exists for this. Workaround:
  write the payload to a file (atomically) and call an argument-less
  function that reads it. And NAME the function carefully: a function
  called `show` collides with the ipc show subcommand, and `qs ipc call
  target show` prints the metadata listing instead of calling (exit 0 --
  a silent wrong-answer; `drain` is what 000619 uses).
- QML-side debugging trick: restart with stderr captured via `uwsm app -- sh -c "exec quickshell 2>>~/.cache/qs-debug.log"` (plain `uwsm app -- quickshell` sends stderr nowhere findable; the journal has nothing).
- HOT-RELOAD DOES NOT FIRE on link_tree'd QML files replaced by sed -i / editors that rename-replace (the watcher holds the replaced inode; verified live: edits sat unapplied through three reload attempts). After editing the repo's QML, restart quickshell. From agent bash, launch via the compositor so the process is not a child of the tool call (a foreground `uwsm app -- quickshell` from the bash tool BLOCKS the call and dies when it aborts): `hyprctl dispatch 'hl.dsp.exec_cmd("uwsm app -- quickshell")'`. stderr goes to quickshell's own log at /run/user/1000/quickshell/by-id/<id>/log.qslog (binary framing; grep --text). A new .qml file in the repo is NOT visible to a running shell until it is symlinked into the live ~/.config/quickshell/ -- otherwise the load dies with "X is not a type". QML's JS engine (V4) rejects OBJECT spread `{...obj}` outright (array spread `[...a, b]` is fine) and quickshell has no QtQuick.Controls in this config by design.
- RESTART MEANS KILL FIRST: quickshell is NOT single-instance. A plain relaunch leaves the old instance running beside the new one, both rendering the bar/panels, and the orphan grows (2026-11-06: a 09:09 instance survived two relaunches, peaked 3.1G RSS + 600M swap over 2.5h -- repeated config-reload churn does not return QML memory -- until earlyoom shot it; its replacement idled at 83M). Restarting is desktop-visible (bar blinks off/on) and needs the user's go-ahead; then `pkill -x quickshell` (exact name -- no self-match trap), wait a beat, then the hyprctl dispatch exec_cmd above. Orphan check: `pgrep -a quickshell` (also check RSS: an instance far above ~100M after a dev-heavy session needs a restart).
- Debug probes: temp IpcHandler function in shell.qml callable via `quickshell ipc call shell <name>` gives a fully remote test loop (state + dispatch + returns) without touching the mouse.
- Window selectors need the "address:" prefix (hyprctl reports bare 0x..; the bare form does not resolve). Key names are case-insensitive.
- hl.monitor fields: output, mode ("2256x1504@60.0" | "preferred"), position, scale, disabled (bool), transform, reserved. Disable a panel: {output=..., disabled=true}.
- `hyprctl binds -j` returns dispatcher='__lua' for every bind -- unusable for reconstruction; the hypr-keybinds cheatsheet parses bindings.lua source.
- Float-at-creation: window rule on initial_title="^(hypr-float.*)$" + hypr-float-launch -- no tile-then-float flash.
- TRAY DRAWER (Tray.qml, 2026-11-21): opens on 120ms hover dwell (Timer; HoverHandler covers the whole row so chevron->icons stays open), 100ms close grace, 200ms OutCubic width reveal; leadGap 8/trailGap 10 keep the 17px inter-icon rhythm. Right-click menus go through a QsMenuAnchor (NOT modelData.display()) so anchor.visible can pin the drawer open for the menu's lifetime; close() the anchor BEFORE swapping menus (setMenu mid-open leaves mOpen set and open() then refuses -- latch-shut). Platform menus are QtWidgets: the UseQApplication pragma in shell.qml is load-bearing.
- QUICKSHELL RESTART COST: every StatusNotifierItem registration is dropped (apps re-register only when they next launch -- Steam was the only one, so the tray reads empty after a restart even though nothing is broken). Keep the chevron visible on an empty tray; hiding it reads as "the drawer vanished".
- The stock qmllint cannot parse `pragma ComponentBehavior: Bound` (exit 255, no diagnostics -- meaningless result). Strip that line to syntax-check: grep -v '^pragma ComponentBehavior' file.qml > /tmp/x.qml && qmllint /tmp/x.qml.
- Do NOT live-test destructive scripts (hypr-kill-workspace closes ALL windows on the ACTIVE workspace; a switch that hasn't landed kills your own terminal).

## media-keys wrapper (~/.local/bin/media-keys, linked by migration 000310)

- Volume via wpctl (VOL_MAX=150, fallback cap -l 1.5), brightness via brightnessctl. NO OSD -- the user prefers live waybar icon+percent; swayosd is unused (autostart removed).
- TRAPS: (1) Hyprland's exec PATH does NOT include ~/.local/bin -- binds MUST use explicit ~/.local/bin/<script> paths (bare names are "command not found" on keypress; interactive-shell testing misses this). (2) swayosd 0.3.2 brightness is BROKEN on intel_backlight max 192000 (raise no-ops/lowers, lower RAISES, returns rc=0 instantly -- hang-detectors never catch it; recorded here in case swayosd ever returns). (3) the `video` group membership that lets brightnessctl write /sys/class/backlight/* is owned by migrations/000400-power-management.sh -- it moved there when swayosd (and its migration) died; a fresh checkout that skips that migration gets silent brightness failures.

## Waybar

- Workspace CLICK works: the dotfiles nix flake overlays waybar with upstream PR #5013 (stock waybar 0.15.0 hardcodes the dead legacy `workspace` dispatcher, which no-ops under Hyprland's Lua IPC). overlays/waybar-pr5013.patch.
- Workspaces module = native hyprland/workspaces, original git-HEAD theme (the user explicitly reverted a custom look). The custom/wsN modules + waybar-ws-daemon (systemd user service) built before the overlay are dead code, kept only for revival if the overlay is dropped.
- Workspace switching by mouse: 3-finger horizontal touchpad gesture (native `hl.gesture({fingers=3, direction="horizontal", action="workspace"})`, no plugin). The 0.55+ PR #14633 regression (empty-mod devices overwrote held SUPER on focus-enter, killing super+scroll/drag on multi-device machines) is FIXED in 0.57.1: mods are OR-aggregated across keyboards (shareModsFromAllKBs, verified in source + super+drag live 2026-11-21).
- waybar hyprland/workspaces on-scroll does NOT fire for touchpad scroll (gdk_event_get_pointer_emulated first-line check); external mouse wheel OK.
- PATTERN (daemon work): setsid -f + bash event loops are INCOMPATIBLE (fork signal race kills socat/coproc children); the robust pattern is a systemd USER service + process substitution. Hyprland event socket: ${XDG_RUNTIME_DIR}/hypr/*/.socket2.sock (the FILENAME carries the dot; the instance directory does NOT).

## Window switcher (Super+/)

- hypr-window-switcher-inner uses jq `@tsv` (NOT @csv) -- fzf --delimiter='\t' and cut -f1/-f2 expect real tabs or Enter dispatches garbage.

## Notifications (quickshell, commits 4490f8e + fbe8491)

- Model: toasts and the super+N panel are two views of one in-memory list (server.trackedNotifications, cap 50, arrival-order). close() hides from the toast stack only (it stays in history); remove()/removeAll() (dismiss()) are the only deleting paths; activate() = default action else Compositor.focusWindowFor(). Toast: click activate, right-click/X close only, X top-right with appName reserving Theme.notificationCloseReserve (24). Panel: newest first, relative ages from Notifications.received (Notification has no time property), Clear + same DND toggle as the bell. NO cross-reboot persistence (quickshell persistenceSupported is a spec advertisement, keepOnReload covers config reloads only).
- Bar bell: click toggles silent mode (doNotDisturb -- suppresses toasts, never tracking), right-click opens the panel; ipc notificationPanel() + history count in status(). Keybind family: super+comma dismiss, +SHIFT all, +SHIFT+ALT restore, +ALT restore+invoke, +CTRL+SHIFT dnd, super+N panel.
- NotificationContent.qml is the shared body renderer for toast + panel row (metaText = the panel's age label).
