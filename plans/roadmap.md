# Roadmap

For anyone deciding what to work on next.
When you would read this: at the start of a piece of work, or when
the order of work should change.

The queue. The list is the plan: stories in the order they should be
done. Edit the order whenever the order should change.

For the format of a story: [stories/README.md](./stories/README.md).
For how work flows from here:
[../docs/dev/workflows/plan.md](../docs/dev/workflows/plan.md).

## Now

- **DEB-6: Ledger Live on the desktop** -- in flight, nearly done: the
  install (nix tier), udev rule, and launcher entry are built and live
  on debbie (migration 000618); the gate that remains is physical:
  plug the Nano S Plus, bless it once via `usb` (USBGuard blocks the
  first plug by design), and the app recognizes it.

## Next

- **Secure Boot enrollment** -- the operator's physical trip: firmware
  Setup Mode, then `sbctl enroll-keys -m`. The staging (000613) is
  deployed and inert by design; enrollment stays manual because it
  is the one step that can make the machine unbootable. No story
  file until the window is real -- the operator schedules it.

- **The substitution caps rollback** -- when the router/tunnel fix
  lands (the homelab's OPS-72 window), revisit the local posture:
  the `http-connections 2` cap and the IPv4 preference (000614) were
  honest answers to a broken path, and a fixed path may not need
  them. A story then; an [open question](./open-questions.md) now.

<!-- A dead idea is removed completely -- see plans/README.md. -->
