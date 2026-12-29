pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// The USBGuard decision surface's state (DEB-7, 000619).
//
// Division of labor: usbguard-prompt.service owns the `usbguard
// watch --exec` process, and its handler script (root/home/.local/bin/
// usbguard-prompt) parses the event env and routes a blocked insert
// to the spool + `qs ipc call usbguard drain` below. This singleton
// holds the decision queue; UsbguardPrompt.qml is the centered panel
// the operator decides on; the decided command runs through the
// guard Process below. (2026-12-29) The handler's allowed-insert and
// removal banners are gone: a rule-governed device was already
// decided, so replugging a dock no longer pops a dozen "allowed"
// notifications -- the only popups left are this panel, its dead-shell
// toast fallback, and the operator's own decision confirmations.
//
// Posture: default-deny is untouched. decide("keep") runs no command;
// an empty queue closes the panel; a failed allow shows a critical
// banner telling the operator the device is still blocked. The id in
// a queued device is usbguard's numeric device id, never free text,
// so the command below interpolates nothing operator-typed.
//
// V4 note: no object spread in this file -- QML's JS engine rejects
// it outright (array spread is fine); the hyprland.md rule.
Singleton {
  id: root

  // [{id, name, serial, vpid}] -- array spread only, see V4 note.
  property var queue: []

  readonly property var pending: queue.length > 0 ? queue[0] : null

  // What decide() last ran, so the guard collector can report the
  // outcome with the device's identity attached.
  property var lastDecision: null

  function open(): void {
    Overlays.current = Overlays.usbguardPrompt;
  }

  // Called from the shell IpcHandler (target "usbguard", function
  // "drain" -- "show" collides with the ipc show subcommand in the
  // CLI's parser and routes to metadata instead of the call).
  // Argument-less: the 0.3.2 CLI's call parser never creates the
  // positional slot for a string param (int params parse fine), so the
  // handler script writes the request to a spool file first and the
  // no-arg call just tells the shell to drain it. The call's success
  // still tells the handler the shell is alive -- a dead shell fails
  // the call and the handler falls back to the notification toast.
  function drain(): string {
    spool.running = true;
    return "queued";
  }

  // The single decision entry point: the panel's buttons, its Esc and
  // Enter keys, and a click on the scrim all end up here. "keep" is
  // the no-op that leaves the device blocked -- the safe default.
  function decide(choice): void {
    const dev = root.pending;

    if (!dev)
      return;

    root.queue = root.queue.slice(1);

    if (choice === "allow-perm" || choice === "allow-session") {
      const perm = choice === "allow-perm" ? " --permanent" : "";
      root.lastDecision = {
        dev: dev,
        session: choice === "allow-session"
      };
      guard.command = ["sh", "-c",
        "usbguard allow-device " + dev.id + perm + " && echo ok || echo failed"];
      guard.running = true;
    }

    if (root.queue.length > 0) {
      // A second blocked device is already waiting: the panel stays
      // up and shows the next one instead of closing.
      open();
    } else if (Overlays.current === Overlays.usbguardPrompt) {
      Overlays.close();
    }
  }

  Process {
    id: spool

    // Drains the handler's spool dir: one pending-*.json per blocked
    // insert, each a single line, written atomically (tmp + mv) by the
    // handler so this read never sees a half-written file. cat then rm
    // per file keeps a burst of inserts from losing anyone.
    command: ["sh", "-c",
      "d=${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/usbguard-prompt; " +
      "for f in \"$d\"/pending-*.json; do [ -f \"$f\" ] || continue; " +
      "cat \"$f\"; rm -f \"$f\"; done"]

    stdout: StdioCollector {
      onStreamFinished: {
        const lines = this.text.split("\n");

        for (let i = 0; i < lines.length; i++) {
          const line = lines[i].trim();
          if (line === "")
            continue;

          let req;

          try {
            req = JSON.parse(line);
          } catch (e) {
            continue;
          }

          if (!req || !req.id)
            continue;

          const dev = {
            id: String(req.id),
            name: req.name || "unknown device",
            serial: req.serial || "",
            vpid: req.vpid || ""
          };

          root.queue = [...root.queue, dev];
        }

        if (root.queue.length > 0)
          root.open();
      }
    }
  }

  Process {
    id: guard

    stdout: StdioCollector {
      onStreamFinished: {
        const d = root.lastDecision;
        root.lastDecision = null;

        if (!d)
          return;

        const ok = this.text.trim() === "ok";
        const scope = d.session ? "this session" : "permanent";
        const body = "id " + d.dev.vpid + ", serial " + (d.dev.serial || "none") + ".";
        banner.command = [
          "notify-send", "--app-name=usbguard",
          "--icon=drive-harddisk-usb",
          ok ? "--urgency=normal" : "--urgency=critical",
          ok ? "Allowed (" + scope + "): " + d.dev.name
             : "FAILED to allow: " + d.dev.name,
          ok ? body : body + " Still blocked -- use the usb CLI."
        ];
        banner.running = true;
      }
    }
  }

  Process {
    id: banner
  }
}
