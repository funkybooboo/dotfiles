# DEB-1: the debbie lockdown

As the operator, I want this workstation locked down and instrumented so that tampering, unwanted devices, and unwanted egress all meet a wall -- and so I can see the whole posture in one command.

**Status**: done (planned and shipped 2026-12-15, one day; the fleet half of the plan lives in the homelab repo's stories)

## What shipped

- **USBGuard** -- block-by-default, the initial policy generated from every attached device (the WD19 dock chain, keyboard, tablet, scanner, fingerprint reader) before the service ever starts, never regenerated over the operator's curated rules.conf. The rescue hatch is documented in the daemon conf header.
- **The USBGuard user surface** -- usbguard-notifier via nix (upstream ships no GUI; both wiki substitutes are AUR-only, excluded by tier policy), pop-ups on every device event, and the `usb` fish function: list devices, name the blocked, print the approve command.
- **OpenSnitch** -- strict deny-default (the only delta from the upstream package config), eleven seeded rules covering the pre-login no-UI window (dhcp, dns, ntp, tailscaled) plus pacman, ssh, the NFS mount helper, and the alert path; QueueBypass stays true so a dead daemon fails open; the upstream network_aliases file deployed so the boot log is clean.
- **AIDE** -- nix tier (Arch dropped aide to AUR-only), the v0.19 config with per-boot churn excluded by review, the nightly 02:40 timer, and the OnFailure ntfy alert unit proven end to end on a real phone delivery.
- **auditd extension** -- persistence-surface watches (cron, systemd units, ld.so.preload, the lockdown's own policy files) and the dropper exec rules for /tmp, /var/tmp, /dev/shm, proven live on a deliberate catch.
- **sysctl pins** -- suid_dumpable and send_redirects joined the tracked hardening conf.
- **The interfaces** -- `sec` (one-screen posture, exit-coded, fail-soft) and `sec --deep` (the privileged pass: all fourteen audit keys verified, real event counts per watched key, the on-demand AIDE diff), plus `usb`, the opensnitch tray, the notification pop-ups, and the phone alert stream.
- **Secure Boot** -- sbctl staging with every EFI binary signed and registered (the pacman hook keeps them signed), keys enrolled with Microsoft's vendor keys kept, verified by the fully-green `sec` screen.

## The traps caught live, all fixed

- `AuditBackend=auditd` is an invalid value -- the man page allows exactly FileAudit or LinuxAudit; the daemon refused to start.
- The usbguard package ships an EMPTY rules.conf -- an existence check mistook the placeholder for a curated policy, which would have armed block-by-default on an empty ruleset; only a non-empty file may count.
- OnFailure belonged in the [Unit] section -- the misplaced key was silently ignored and the ntfy alert leg was dead until the homelab's systemd-analyze lint caught it.
- The sbctl sign loop's glob ran in the unprivileged shell -- /boot is root-only, so the UKIs (the actual boot entries) were never signed until the verify step caught it one step before enrollment would have made the machine unbootable.

## Acceptance criteria

- [x] Every lockdown unit active and verified from the operator's own terminal
- [x] The alert chain proven end to end: a real check, a real diff, a real failure, a real phone delivery
- [x] The drop_exec detector proven on a real execution from /tmp
- [x] USBGuard enforcing with pop-ups and the one-command approve workflow
- [x] OpenSnitch prompting, rules curated, the boot log clean
- [x] Secure Boot enabled, `sec` fully green, exit code 0
- [x] AIDE baseline at the end state; nightly checks silent when clean
