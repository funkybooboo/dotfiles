# DEB-5: the pi-agent skills cleanup lands in dotfiles

As the operator, I want the Hyprland reference living in this
repo's docs and the repo-specific skills gone from the tracked
tree, so that a fresh machine converges to a pi-agent carrying
only harness-level skills -- no homelab, 8bit-computer, or other
repos' knowledge here, and nothing resurrects from a stale tracked
copy.

## What lands

- The Hyprland/Quickshell/Waybar reference (the reload-kills-drags
  mechanism, the Lua-era hyprctl facts, quickshell restart
  discipline, media-keys traps, the waybar overlay, the
  notification model) moves from the pi-agent skill shape to
  [docs/operator/hyprland.md](../../docs/operator/hyprland.md).
- The tracked skill copies whose knowledge now lives in its owning
  repo are removed from root/home/.pi/agent/skills/:
  hyprland (this port), crumb (8bit-computer DEV-002), proxmox,
  ssh-fleet, and truenas (homelab OPS-79/80). Their live symlinks
  died with the porting commits; removing the tracked copies is
  what keeps the next machine from resurrecting them.

## Acceptance criteria

### AC1: the reference is a doc

Given any question the hyprland skill could answer, when the
reader opens docs/operator/hyprland.md, then the answer is there,
in the operator's docs home, indexed in docs/README.md.

### AC2: the tracked tree matches the doctrine

Given this commit, when root/home/.pi/agent/skills/ is listed,
then only the harness-level skills remain (ascii-convert,
career-presence, communication, no-prose, statechart) -- every
repo-specific skill is gone from the tracked tree and from the
live tree.

## Status

doing (2026-12-18) -- operator-directed the same day ("only
skills that are non-repo-specific and are pi-agent specific"); the
port and removals are complete in the landing commit, the
done-flip and its history record are the operator's review away.
