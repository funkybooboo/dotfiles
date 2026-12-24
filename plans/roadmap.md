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

- **DEB-15's gate** -- career-presence (the private repo) is up with
  its README and the surface docs, the dotfiles skill is generic
  (playwright-chromium), and setup.sh converges a fresh machine into
  one clone; the story closes done when the operator confirms
  `git submodule status` in the clone shows all three surfaces at
  their published heads.
- **DEB-12's gate** -- the dedupe is live on this machine; the
  story closes done when the operator confirms the launcher
  lists OrcaSlicer and Neovim exactly once, both launching.
- **DEB-14's gate** -- the virt-manager interpreter pin is live;
  the story closes done when the operator clicks Virtual Machine
  Manager in the launcher and the window opens.

## Next

- **The substitution cap rollback** -- when the router/tunnel fix
  lands (the homelab's OPS-72 window), revisit the one remaining
  lever: the `http-connections 2` cap, honest posture for a path
  that kills parallel flows. The IPv4 preference (000614) is
  permanent by decision
  ([ADR-001](./adrs/001-ipv4-preference-permanent.md)), not a
  rollback candidate. A story then; an
  [open question](./open-questions.md) now.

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

- **The native-app sandboxing arc (parked, documented)** -- the
  fleet-lockdown gap that remains after DEB-10: native GUI apps run
  unsandboxed (opensnitch gates their network; nothing else
  constrains them), while flatpaks sandbox by construction. A future
  bubblejail-class arc could confine the big natives. Real work,
  deliberately unscheduled: usbguard + opensnitch + auditd hold the
  line, and the cost/benefit has not earned a queue slot. Revisit
  when the boundary's posture asks for it, not before.

<!-- A dead idea is removed completely -- see plans/README.md. -->
