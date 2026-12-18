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

## When the tunnel path is fixed, does the http-connections cap come off?

- **Blocks:** the cap-rollback story on the roadmap
- **Context:** the `http-connections 2` cap was an honest answer to
  a proven-broken path: the tunnel kills parallel flows. The
  000614 verdict found the cap inert for nix's substitution
  fetches but right posture for the plain downloader, so the
  question is whether a fixed path earns the parallelism back. The
  fix rides the router (the homelab's OPS-72 window), not this
  machine. The IPv4 preference that shipped in the same pass is
  permanent by operator decision
  ([ADR-001](./adrs/001-ipv4-preference-permanent.md)) and is not
  part of this question.
- **Options:** remove the cap once the path is proven fixed
  (re-run the parallel-curl reproduction first); keep it as
  permanent posture too; keep it until at least one migrate run
  has ridden the fixed path clean.
