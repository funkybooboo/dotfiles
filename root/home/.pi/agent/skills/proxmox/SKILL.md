---
name: proxmox
description: >
  Homelab Proxmox VE cluster reference: node topology and quirks, SSH access patterns,
  CT/VM inventory with web ports, HA state, load balancer, static IP scheme,
  media CTs, gcx Grafana CLI, pct migrate. Triggers: proxmox, pve, PVE node, CT, vmid,
  ha-manager, pct, pvesh, corosync, cluster, balancer, homelab, jellyfin, navidrome, freshrss,
  syncstorage, omnivore, audiobookshelf, metube, tailscale serve, gcx, grafana.
---

# Proxmox homelab reference (updated 2026-12-03)

## Cluster topology (pve-cluster, PVE 9.3)

- LAN 192.168.1.0/24. 5 amd64 PVE members, corosync 5 votes,
  quorate. Tailnet: tail54538d.ts.net.
- **pve-thermaltake .3** -- media row + infra row; the ONLY GPU
  (jellyfin NVENC). Load avg is its steady state.
- **pve-framework .4** -- the heavy tier (8 RAM-pressing CTs).
  Flaky USB-NIC (RTL8156 dongle): crash-resets under load;
  excluded as a balancer target.
- **pve-aspiree15 .5** -- forge + metrics row.
- **pve-aspires .6** -- dashboards + alerts (small, 3.7G RAM).
- **pve-prodesk .7** -- the light tier (12 CTs migrated from
  framework 2026-12-03; i5-8500T 6c, 16G, 141G thin pool).
- **raspberrypi .11** -- corosync-qnetd arbiter, PARKED, NOT a
  PVE node (demoted 2026-12-02); `pvecm nodes` shows exactly 5.
  Even-count QDevice ATTACH remains future work.

## SSH access (from debbie / agent host)

- `ssh root@192.168.1.<x>` works for all 5 PVE nodes (shared
  agent key). MUST be `root@` -- `nate@` is not authorized on
  PVE nodes. Agent has no TTY: key-based only.
- `ssh root@truenas` (192.168.1.10; nate = uid 3000, no sudo).
  Router: `ssh root@gl-mt2500.tail54538d.ts.net` (OpenWrt).
- Homelab repo: ~/Projects/homelab (guests/*.yaml = placement
  truth; the `node:` field is single-source for where a CT lives).

## Guests (35 CTs + VM 300 winbox; rootfs local-lvm INTERIM)

All CT rootfs live on node local-lvm (the 2026-11-30 SMR
incident evicted pve-shared NFS for CT storage; OPS-32 returns
them post-CMR-swap). Static LAN IPs from manifests:

```
   101 postgres .14 @ thermaltake   102 adminer .15 @ aspiree15
   103 ntfy .16 @ aspires           104 prometheus .17 @ aspiree15
   105 grafana .18 @ aspires        106 loki .19 @ thermaltake
   107 mysql .20 @ thermaltake      108 n8n-sandbox .21 @ thermaltake
   201 vaultwarden .51 @ thermaltake
   202 forgejo .52 @ aspiree15      203 gitea-mirror .53 @ aspiree15
   205 jellyfin .55 @ thermaltake   206 navidrome .56 @ thermaltake
   207 audiobookshelf .57 @ thermaltake
   208 metube .78 @ thermaltake (media acquisition; youtube share)
   -- prodesk (the light tier, 12):
   211 it-tools .61  212 searxng .62  213 excalidraw .63
   214 drawio .64    215 freshrss .65 216 sync .58
   217 cronmaster .59 (tun: tailscale reachable in-CT)
   218 n8n .60      222 opengist .69 226 speedtest .73
   227 apprise .74 (LAN-only, NO tailnet front by design)
   230 writebook .77 (nginx 172.17.0.1:443 model-B shim;
       boot-race systemd override required -- see quirks.md)
   -- framework (the heavy tier, 8):
   219 linkwarden .66 + 220 meilisearch .67  221 omnivore .68
   223 jupyter .70  224 bichon .71 + 225 protonmail-bridge .72
   228 campfire .75 + 229 fizzy .76
```

- VM 300 = winbox1 @ pve-framework (returned 2026-12-03 after the
  Kiyo passthrough session -- thermaltake's 15G RAM too tight for a
  permanent 8G VM; clean move, no snapshot). balloon 4096, LAN .84,
  ssh nate@.84 + RDP enabled; installer ISOs live on BOTH framework
  and thermaltake local:iso (md5-verified copies) so the VM can be
  hosted on either node; USB passthrough recipe: plug device into
  the hosting node -> qm set 300 -usb0 host=<vid:pid>. VMs
  100/114/115/117 = stopped templates.
- Fronts: https://<name>.tail54538d.ts.net via per-CT tailscale
  serve (tailscale state lives IN the CT, survives pct migrate).
- Downloads land on the NFS share (truenas) via the media_mounts
  ansible pattern; metube writes /mnt/media/youtube.

## HA + balancer state (2026-12-03 truth)

- **No CT is HA-managed** -- ha-manager idle since 2026-11-22;
  local-lvm rootfs makes cross-node restart impossible, so HA
  stays parked until the OPS-32 return to shared storage.
  The rules-based API (ha-manager rules) applies when it resumes.
- pve-balance ran on the Pi (1h timer; score = 0.7*load15/cores
  + 0.3*memused/memtotal; excluded pve-framework; per-arch
  families). After the Pi's arbiter re-role, verify it still
  runs before relying on it.
- **Moving a CT**: `pct migrate <vmid> <target> --restart` --
  handles local-lvm (dd of the LV over the net at ~115MB/s,
  ~85s per 8G CT; static IP + tailscale identity travel with
  it; no downtime beyond the copy). Update the manifest `node:`
  field + converge after.

## gcx (Grafana 13 unified storage CLI)

- Folders: `gcx resources get folders -o json`; one folder PER FILE
  (multi-doc YAML counts as 1 resource on push). Dashboards:
  `gcx dashboards create -f <file> --api-version dashboard.grafana.app/v1beta1`;
  folder is set via annotation `grafana.app/folder: <slug>uid`, NOT a spec field.
- Dashboards live in ~/Projects/homelab under services/observability/grafana/.
  Config ~/.config/gcx/config.yaml context `local` ->
  http://grafana.tail54538d.ts.net:3000. `gcx dashboards snapshot` needs
  the image-renderer plugin (Grafana CT 105 does not have it -> no PNG snapshots).

## The old-LAN fossil warning

Anything referencing 192.168.8.x, CT ids 10x-13x mapped by
"CTID-80" IP formula, PVE 8, arm64 Pi-as-node, or "all CT rootfs
on pve-shared" is PRE-GREENFIELD stale -- trust the manifests
and `pct list` per node, not old records.
