# 000614-gai-ipv4-preference.sh -- prefer IPv4 for dual-stack destinations
# Installs: --
# Deploys: /etc/gai.conf
# Enables:  --
# Note: this machine's IPv6 internet path (the Proton exit tunnel)
#       HANGS -- proven 2026-12-15: curl -6 to cache.nixos.org never
#       transfers a byte; curl -4 completes the identical URL at full
#       speed. nix's libcurl prefers IPv6 when a AAAA record answers,
#       so every binary-cache fetch died mid-transfer with "Failed
#       sending data to the peer" and the substituter got disabled --
#       the long-standing "nix profile upgrade failed" migrate warning.
#       (The 009-allow-nix firewall rule was added the same night and
#       stays -- prompt hygiene -- but the firewall was never the
#       cause; the timing coincidence was the strict firewall going
#       live the same hour.)
# Note: gai.conf affects address SELECTION only. IPv6-only
#       destinations (the tailnet's fd7a: names) have no IPv4
#       alternative and are untouched.
# Note: the REAL fix is the IPv6 path itself (router/tunnel -- the
#       network block's territory, recorded in the conf header and the
#       migration registry). This is the local workaround.
# Verify: after this runs, `nix profile upgrade --all` completes, and
#         curl no longer stalls on dual-stack hosts.

[[ -n "${_COMMON_LOADED:-}" ]] || source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

section "gai.conf IPv4 preference"

deploy_etc_file "$DOTFILES_ROOT_ETC/gai.conf" "/etc/gai.conf" 644

# Sanity: the preference line must be present and uncommented.
if grep -qE '^precedence ::ffff:0:0/96' /etc/gai.conf 2>/dev/null; then
  ok "getaddrinfo prefers IPv4 for dual-stack destinations"
else
  warn "gai.conf deployed but the preference line is not active -- check the file"
  _add_warning "gai.conf IPv4 preference not verified active; nix downloads may still stall"
fi
