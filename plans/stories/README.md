# Stories

For anyone proposing, reading, or shipping a piece of work.
When you would read this: you are about to propose work, or you want
to know what a story should look like.

A story is one file here, named `DEB-nn-short-title.md`. The prefix
names the role the story serves; the role and its prefix are declared
in [../README.md](../README.md).

## The template

```markdown
# DEB-nn: short title

As the operator, I want <capability>, so that <benefit>.

**Status**: planned

## Acceptance criteria

- [ ] Given <a state>, when <an action>, then <an outcome>.
```

## What makes a story healthy

- **Vertical.** The role can see the result. "Improve the tooling" is
  not a story; "as the operator, I want a migrate run that reports
  its own failures" is.
- **Checkable.** Every criterion is a given/when/then scenario, so
  done is a fact, not a feeling.
- **Small and independent.** A few focused sessions; no story waits
  on another. Split by finding the smaller visible slice, never by
  architectural layer.
- **Honest.** The story captures the need; the solution is
  negotiable until the build starts.

## The lifecycle

1. **planned** -- proposed, queued on the [roadmap](../roadmap.md).
2. **doing** -- being built ([the build
   workflow](../../docs/dev/workflows/build.md)).
3. **done** -- acceptance criteria met; the story file stays here as
   the record, and its dated record lands in
   [../history/](../history/) ([the ship
   workflow](../../docs/dev/workflows/ship.md)).

Every commit cites the story it serves: the header opens with the
story or its topic, and the footer carries `Story: DEB-nn`
([tools/commitlint.sh](../../tools/commitlint.sh) rejects anything
else).

A dead idea is removed completely -- the rule lives in
[../README.md](../README.md).
