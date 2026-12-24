# DEB-14: virt-manager opens from the launcher

As the operator, I want clicking Virtual Machine Manager in the
application launcher to open the manager, so that the virtualization
stack is reachable without a terminal workaround.

**Status**: doing (the fix is live; the gate is the operator's next
launcher click)

## What shipped

- **The interpreter pin, both binaries** (000511, the 000309
  chromium pattern) -- the packaged /usr/bin/virt-manager and
  /usr/bin/virt-install both launch through
  `#!/usr/bin/env python3`, and the session PATH puts mise's
  python/latest first, an interpreter with no PyGObject
  (python-gobject is a system-python package); every launch,
  launcher and terminal alike, died on `import gi` before a window
  appeared. ~/.local/bin wrappers exec the packaged scripts under
  /usr/bin/python3, and a same-ID desktop override in
  ~/.local/share/applications pins the launcher's Exec to the
  virt-manager wrapper's absolute path, immune to session PATH
  ordering.

## Acceptance criteria

- [x] Given a terminal, when `virt-manager` runs, then the manager
  window opens under the system interpreter (live-verified: the
  `import gi` death is gone).
- [ ] Given the launcher entry for Virtual Machine Manager, when
  clicked, then the manager window opens.
- [x] Given a re-run of the 000511 migration, when both links already
  exist, then they are skipped (idempotent).
