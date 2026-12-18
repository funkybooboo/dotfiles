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

Nothing in flight. The queue's top item is the operator's to
schedule, not the agent's.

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

- **The USBGuardGUI fork arc** -- [DEB-9](stories/DEB-9-usbguard-gui-fork.md):
  upgrade the onyks-os GUI's notification flow (action choices,
  options as settings) on a funkybooboo fork pinned like the other
  sources/* projects, PR upstream through their design-first process
  (issue -> DCO commits -> make verify), and once the upgraded flow
  is driven live and LIKED, retire the custom QML panel (000619's
  legs) -- the GUI becomes the whole surface again, by merit this
  time. Eyes open: notifications fire only while the GUI runs, so
  this arc re-opens the resident/tray question tonight's shape
  closed; the fork's design conversation should treat a livable
  resident mode as first-class. Scheduled by the operator naming the
  story; starts at the operator's word.

<!-- A dead idea is removed completely -- see plans/README.md. -->
