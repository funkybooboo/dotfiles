# Open Questions

Decisions not yet made. For anyone deciding what deserves thought
before work starts.
When you would read this: before planning work that depends on an
unmade choice, or when you have a question the repo cannot answer
yet.

The boundary: a question that has been answered becomes an ADR in
[adrs/](./adrs/README.md) and is deleted from here. A question that
is merely recorded is not being avoided -- it is being kept findable.

Format, one section per question:

```markdown
## <the question, as a question>

- **Blocks:** <story ids or "nothing yet">
- **Context:** what a decider needs to know
- **Options:** what has been considered so far, honestly labeled
```

## Should the Ubuntu branch live or die?

- **Blocks:** nothing yet
- **Context:** `feat-ubuntu-support` exists as a remote branch with
  early work toward a second, Ubuntu machine. Debbie is Arch and
  this repo's migrations are Arch-shaped (`pacman`, the AUR
  helpers, systemd-analyze as a gate); supporting a second distro
  is a real fork in the migration engine, not a portability patch.
- **Options:** carry the branch as a live second target (cost:
  every migration written twice); declare debbie-only and remove
  the branch completely (the repo records no dead ideas); wait for
  the second machine to be real before deciding.

## When the tunnel path is fixed, which substitution caps come off?

- **Blocks:** the caps-rollback story on the roadmap
- **Context:** the `http-connections 2` cap, the IPv4 preference
  (000614), and the nix-daemon restart that deploys it were honest
  answers to a proven-broken path: the tunnel kills parallel flows
  and hangs on IPv6. The fix rides the router (the homelab's
  OPS-72 window), not this machine.
- **Options:** remove all of them once the path is proven fixed
  (re-run the parallel-curl reproduction first); keep the
  IPv4 preference as permanent posture (a tunnel's IPv6 path
  failing again costs a full nix build from source to notice);
  keep everything until at least one migrate run has ridden the
  fixed path clean.
