# 000609-opensnitch.sh -- OpenSnitch application firewall (fleet lockdown block)
# Installs: opensnitch (the single Arch package carries daemon + UI + the
#            eBPF objects -- no AUR helper anywhere in this block)
# Deploys: /etc/opensnitchd/default-config.json,
#           /etc/opensnitchd/rules/*.json (the seeded allow-list)
# Enables: opensnitchd.service
# Note: the tracked config is the upstream package file with ONE key
#       flipped: DefaultAction allow -> deny (strict from day one, the
#       operator's call 2026-12-16). InterceptUnknown stays at the
#       upstream false DELIBERATELY: with it true, kernel-originated
#       traffic (the NFS automount, the wireguard tunnel) prompts with no
#       owning process, and with no UI connected the prompt times out
#       into a deny -- which would break the automount. The honest
#       limitation this accepts: kernel-space egress is not prompted.
#       QueueBypass stays true: if the daemon dies, traffic flows
#       (fail-open -- a broken firewall must not take the laptop's
#       network down with it).
# Note: the rules seed everything that must survive the PRE-LOGIN window
#       with no UI connected (dhcp, dns, ntp, tailscale) plus the boring
#       operator traffic (pacman, ssh, the NFS mount helper) and the
#       alert path (root curl to the ntfy topic). Browsers and dev tools
#       are deliberately unseeded -- they are curated at the GUI, which
#       is the tool's whole point. The 000-deny-tmp rule rejects
#       connections from binaries in the dropper dirs outright.
# Note: FIRST SESSION AFTER ENABLING: launch the UI immediately
#       (opensnitch-ui, or just log in -- autostart.lua starts it) and
#       run the curation pass. Until the UI connects, every non-seeded
#       outbound connection denies after the prompt timeout.
# Note: eBPF check on first boot -- the Arch package builds its eBPF
#       objects against the current kernel line; on a mismatched kernel
#       the daemon logs a load failure and the config's ProcMonitorMethod
#       can be flipped to "proc" (weaker process view, still functional):
#         journalctl -u opensnitchd | grep -i ebpf
# Note: this box runs ufw for the inbound policy; opensnitch rides the
#       nftables OUTPUT path (its own table, no ufw interaction).
# Note: OpenSnitch/USBGuard are LAPTOP-ONLY by decision -- headless
#       boxes get nothing interactive (the homelab's policy point is the
#       router + VLANs; the fleet lockdown review records the call).

[[ -n "${_COMMON_LOADED:-}" ]] || source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

section "opensnitch"

install_pacman opensnitch

# The tracked daemon config (deploy_etc_file backs up the package default
# on first deploy -- recovery is restoring that backup).
deploy_etc_file "$DOTFILES_ROOT_ETC/opensnitchd/default-config.json" \
  "/etc/opensnitchd/default-config.json" 644

# Network aliases (upstream daemon/data/network_aliases.json): the daemon
# WARs on every start when this file is absent (cosmetic but noisy in the
# journal), and the names LAN/MULTICAST become usable in rules. Tracked
# verbatim from upstream.
deploy_etc_file "$DOTFILES_ROOT_ETC/opensnitchd/network_aliases.json" \
  "/etc/opensnitchd/network_aliases.json" 644

# Seed the rules BEFORE the daemon starts, so the first enable never
# denies anything on the seed list. The directory is the daemon's own
# -rules-path (from its unit file).
for _rule in "$DOTFILES_ROOT_ETC"/opensnitchd/rules/*.json; do
  deploy_etc_file "$_rule" "/etc/opensnitchd/rules/$(basename "$_rule")" 644
done

enable_system_service "opensnitchd.service"

# First-run verification, non-fatal: daemon up and the seed list loaded.
if sudo systemctl is-active --quiet opensnitchd.service; then
  _rules=$(sudo ls /etc/opensnitchd/rules/*.json 2>/dev/null | wc -l)
  ok "opensnitchd active, ${_rules} seeded rules loaded"
else
  warn "opensnitchd did not start -- check journalctl -u opensnitchd"
  _add_warning "opensnitchd failed to start; check the journal (eBPF load failures flip ProcMonitorMethod to proc)"
fi
