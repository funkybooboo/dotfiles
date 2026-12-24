# Repository contents

Layout of this repo and the scripts it installs.

## Repository layout

```
dotfiles/
|-- flake.nix         # nix packages (allowUnfree, pinned nixpkgs)
|-- flake.lock        # pinned nixpkgs revision
|-- devenv.nix        # the guards' locked runtime + the guard tasks
|-- devenv.lock       # pinned nixpkgs for the guard runtime
|-- migrate.sh        # preflight -> run migrations in order -> summary
|-- setup.sh          # post-reboot: secrets, repos, NAS, project clone/refresh
|-- migrations/       # NNNNNN-name.sh, idempotent, each owns one concern
|-- tools/            # the repo's own gates and helpers:
|                     #   lint.sh (the pre-commit gate), rulebook.sh
|                     #   (RULEBOOK.md's table), commitlint.sh,
|                     #   selftest.sh (the guards' self-test), mine.sh
|-- plans/            # the planning layer: roadmap, stories, specs,
|                     #   adrs, open questions, dated history
|-- RULEBOOK.md       # every enforced rule, its enforcer, its proof
|-- AGENTS.md         # the router for AI assistants working here
|-- .github/          # CI: the same guard commands, on the locked runtime
|-- .githooks/        # pre-commit (secrets + the lint gate),
|                     #   commit-msg (the message rules) (000617)
|-- sources/          # git submodules: consumed in place or built from source
|-- docs/             # docs by reader (see docs/README.md):
|   |-- operator/     #   running the machine (these files)
|   `-- dev/          #   changing this repo: workflows, standards,
|                     #     guides
|-- logs/             # run logs (gitignored)
\-- root/
    |-- home/         # -> $HOME (symlinked)
    |-- etc/          # -> /etc (copied with sudo)
    \-- usr/          # -> /usr (copied with sudo)
```

`migrations/_common.sh` provides the helpers every migration may use:
`run_cmd` / `run_cmd_retry`; install tiers `install_pacman`,
`install_nix`, `install_flatpak`; removal `remove_pkg`, `remove_nix`,
`remove_flatpak`, `remove_apt`, `remove_etc_file`; linking `link_file`,
`link_tree`, `link_dir`, `deploy_etc_file`, `unlink_stale`; services
`enable_user_service`, `enable_system_service`,
`enable_system_service_no_start`, `disable_user_service`,
`disable_system_service`; and the from-source stamp machinery
`source_ready`, `source_built_current`, `source_mark_built`. Each migration
guard-sources `_common.sh` so it can run standalone. Conflicts back up to
`<dest>.bak.N`. There is no dry-run mode; to undo a run, see
[Snapshots and restore](migrations.md#snapshots-and-restore).

## Scripts

Migrations link scripts into `~/.local/bin/` and `~/.local/lib/`. The
complete inventory, grouped by what they are for:

**Maintenance and cleanup**

- `update-firmware` -- firmware updates via fwupd; opt-in through
  `./migrate.sh --firmware` because it can require a reboot. Logs to
  `~/.local/state/update-firmware.log`
- `clean-disk` -- orphans, caches, unused flatpaks
- `clean-memory` -- free memory by stopping containers/VMs and clearing caches
- `cleanup-system` -- run all the cleanup/diagnostic scripts in one pass
- `cleanup-audit` -- review security scan logs and recent auditd events
- `package-cleanup` -- review recently installed packages, optionally uninstall
- `backup` -- manual timestamped `.bak` copy of a single file (the same
  convention the migration helpers use on conflicts)
- `btrfs-snapshot` -- manual snapshot of the home subvolume

**Security and status**

- `sec` -- one-screen security posture snapshot (fleet lockdown; exit
  0/1/2 = all green / something down / unknown)
- `dotfiles-drift` -- report what has diverged between this repo and a
  sibling repo with the same layout (the script's own header documents it)

**Secrets, network, containers**

- `secretmgr` -- Proton Pass wrapper (see [Secrets](secrets.md))
- `vpn` -- VPN management (Proton VPN / GlobalProtect)
- `docker` -- `docker`-named wrapper around `podman`
- `homelab-watch.sh` -- off-cluster fleet watcher -> ntfy (000591)

**NAS sync** (000525, plus the 000607 exception)

- `sync-documents`, `sync-music`, `sync-photos`, `sync-audiobooks`,
  `sync-books` -- bidirectional NAS mirrors with `--delete`, driven by timers
- `sync-pi-memory` -- one-way dated snapshots of the pi-agent memory store
  (never pulled back, never mirror-deleted; 000607)
- `~/.local/lib/sync-to-nas` -- the shared bidirectional mirror engine
- `~/.local/lib/check-nas-connection` -- is the TrueNAS share reachable over
  Tailscale?

**Desktop and Wayland** (bound in the Hyprland config; 000310/000320/000400)

- `screenshot` -- grim+slurp region/fullscreen capture
- `screencast` -- toggle screen recording (Super+R)
- `hypr-keybindings-doc` -- regenerate `docs/keybindings.md` from the live
  binds (`--check` exits 1 when stale)
- `hypr-float-apply`, `hypr-float-launch`, `hypr-float-toggle` -- float rules
  helpers
- `hypr-gaps-toggle`, `hypr-opacity-toggle`, `hypr-zoom` -- layout/look toggles
- `hypr-kill-workspace`, `hypr-toggle-display`, `hypr-lid-switch` --
  workspace/monitor control
- `hypr-ocr` -- screenshot to text
- `hypr-tablet-follow`, `hypr-tablet-buttons` -- the Wacom daemons (000586)
- `toggle-lock`, `toggle-touchpad`, `keepawake-toggle`, `nightmode-toggle` --
  session toggles
- `hot-procs` -- detect high-CPU processes, print suggested kill commands
  (never kills anything itself)
- `~/.local/lib/battery-notify` -- battery threshold notifications (000400)
- `~/.local/lib/power-profile-switch` -- AC-adapter-driven profile switching
- `~/.local/lib/good-time-to-run` -- exit 0 only if on AC, idle, low load (the
  maintenance-timer gate)

**App launchers and dev helpers**

- `calendar-tui` -- launches calcure (000500)
- `chromium` -- the ungoogled-chromium wrapper that restores flags-file
  handling (000309)
- `virt-manager` -- the interpreter-pin wrapper: the packaged script's
  env-python3 shebang resolved to mise's PyGObject-less python and
  died on `import gi` before any window; execs it under
  /usr/bin/python3 (000511)
- `virt-install` -- the same interpreter-pin wrapper for virt-install,
  DEB-14's second env-shebang binary (000511)
- `gg` -- generate commit messages / branch names from the git diff
- `ladybird-dev` -- ladybird build helper: incremental install from the
  ~/Projects/ladybird dev tree, `update` = ff-only master roll + rebuild,
  `run` = uninstalled test run (000329 provides deps; the tree is
  operator-owned)
- `rpi-imager` -- the Raspberry Pi Imager GUI wrapper (000546)

Both `migrate.sh` and `setup.sh` mirror all output to `logs/` (gitignored):
`migrate-YYYYMMDD-HHMMSS-PID.log` and `setup-YYYYMMDD-HHMMSS-PID.log`.
