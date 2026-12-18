# 001: the IPv4 preference is permanent posture

## Status

Accepted (2026-12-18)

## Context

The Proton exit tunnel's IPv6 path hangs outright (proven
2026-12-15: `curl -6` to cache.nixos.org never transfers a byte
while `curl -4` completes the identical URL at full speed), and
nix's libcurl prefers IPv6 whenever a AAAA record answers, so
every binary-cache fetch died mid-transfer and disabled the
substituter. Migration 000614 deploys /etc/gai.conf preferring
IPv4 for dual-stack destinations as the local answer. The real
fix is router-side (the homelab's OPS-72 window), and the
roadmap carried the question of which substitution-era caps come
off once the path is fixed.

## Decision

The gai.conf IPv4 preference stays permanently, regardless of the
tunnel fix. It is not a rollback candidate; the open question
narrows to nix.conf's http-connections cap.

## Consequences

A path whose IPv6 leg fails again cannot silently disable binary
substitution -- the failure mode that costs a full nix build
from source to notice stays closed. Dual-stack destinations always
ride IPv4 on this machine even when its v6 path is healthy, and
the preference must survive any future gai.conf rewrite (the
deployed file's header carries this decision).

## Alternatives considered

- Roll the preference back once the tunnel is fixed -- rejected:
  a dead v6 path disables the substituter silently, and noticing
  costs a build from source.
- Keep everything until a migrate run rides the fixed path clean
  -- still the open question for the http-connections cap, not
  for this file.
