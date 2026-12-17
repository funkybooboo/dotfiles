# Plans

The planning layer: how work is proposed, prioritized, and recorded.
For anyone proposing work or wondering where a piece of planning lives.
When you would read this: before proposing work, or when you cannot
remember which file holds which kind of truth.

| Path | What it holds |
|---|---|
| [roadmap.md](./roadmap.md) | the queue: the work, in order. The list is the plan. |
| [stories/](./stories/) | one file per story; the format and lifecycle are in [stories/README.md](./stories/README.md) |
| [specs/](./specs/) | the reasoning behind stories: research, comparisons, the shape of a solution |
| [adrs/](./adrs/) | ADRs: decisions already made, one numbered record each |
| [open-questions.md](./open-questions.md) | decisions not yet made |
| [history/](./history/) | one dated record per shipped story; the [README](./history/README.md) carries the era narrative |

## Roles pick prefixes

Work serves roles; the roles are named here. This repo has one:

- **debbie and her operator** -- the machine this repo builds and the
  person who runs her (the agents acting for that person included).
  Stories: `DEB-nn`; docs homes:
  [../docs/operator/](../docs/operator/) for running her,
  [../docs/dev/](../docs/dev/) for changing this repo.

The number space stays separated the way it has always been: the DEB
numbers are this repo's; the homelab's OPS and USER numbers belong to
that repo and its work. Debbie things live here, homelab things live
there -- never mixed.

The admission rule for the role: nothing is done that does not make
debbie or her operator better off. Work that cannot name its role is
an open question, not a story
([the plan workflow](../docs/dev/workflows/plan.md)).

## The workflow

1. Work is proposed as a story file ([the format](./stories/README.md)).
2. The roadmap queues it; the list is the plan -- edit the order
   whenever the order should change.
3. Every commit opens with the story or the topic it serves and
   cites the story it serves in a `Story: DEB-nn` footer -- both
   enforced by [tools/commitlint.sh](../tools/commitlint.sh).
4. When a story ships, its status flips to done and its dated record
   lands in [history/](./history/). The story file stays: shipped
   stories are records.

A dead idea is removed completely: the story file, the roadmap line,
any spec records. Git history is the archive. The repo records no
dead ideas.

## Records and commits

Two registers carry the repo's own bookkeeping, and both are
enforced: the commit rules above, and
[RULEBOOK.md](../RULEBOOK.md) -- every rule this repo has learned,
paired with the enforcer that holds it and the commit that proves
the enforcer fires.
