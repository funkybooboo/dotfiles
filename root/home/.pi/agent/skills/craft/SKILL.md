---
name: craft
description: >
  The operator's coding, testing, and design doctrine: how code looks,
  how it is shaped, how defects are fixed and verified, and who the
  work serves -- Rust's correctness discipline generalized to all
  languages. Illegal states unrepresentable, parse don't validate,
  errors as values, exhaustive matching, quick fixes harmful,
  why-only comments, the user is whoever consumes the work. Rules
  live in references/ (rules, style, fixing, design, testing,
  per-language). Defaults for the operator's own projects; existing
  project conventions override where the operator is not the owner.
  Use when writing or reviewing any code or test, fixing a bug, or
  making a product or feature decision. Triggers: writing code, code
  review, naming, style, design a type, model data, error handling,
  state machine, newtype, refactor, debugging, quick fix, root cause,
  verification, build a tool, comments, writing tests, test review,
  flaky tests, coverage, product tradeoff, feature scope, UX.
---

# craft

The operator's coding, testing, and design doctrine, in two sayings:

- **Push correctness as early in the pipeline as you can** -- from
  production incident to test to type error to "won't compile." Rust's
  actual gift is that it makes the last category cheap.
- **If you want to go fast, go deep first** -- get the data shape, the
  types, and the model right before the logic. The deep pass is the
  fast one.

Rules are numbered continuously across the reference files: rules.md
holds 1-27, fixing.md 28-32, design.md 33-35.

## Scope and precedence

This doctrine is the operator's default, not universal law. Before writing
or reviewing any code, decide which conventions govern the codebase:

1. **Projects the operator owns** (personal projects, dotfiles, scratch
   repos): apply this skill as written.
2. **Projects the operator does not own or does not control** -- OSS
   contributions, work codebases, anything with other owners or reviewers --
   and any project that ships its own style guide, CONTRIBUTING.md, linter
   config, or documented conventions: those conventions **override this
   skill**. Match the codebase's style, not the operator's personal taste,
   and do not impose these rules on someone else's code.
3. **Always follow the existing norms, standards, and idioms of the
   codebase you are in.** Read the surrounding code before writing. Never
   introduce a new pattern, dependency, or convention without explicit
   approval -- and there must be a concrete, defensible reason for the
   proposal. "It's how the operator would write it" is not a reason.
4. **Repos created from the template** (~/Projects/template) already
   carry this doctrine in-repo: the AGENTS.md router, ledger.md, the
   writing standard, the story discipline. Read the repo's own files
   first -- they are the authority, and this skill is the fallback.

When this skill conflicts with a project's established conventions, the
project wins; flag the conflict to the operator instead of silently picking
a side.

## What to read, when

| Situation | Read |
|---|---|
| Writing or reviewing logic, any language | `references/rules.md`, then `references/<lang>.md` |
| Writing new code or naming anything | `references/style.md` |
| Debugging, fixing a defect, verifying work, repeated non-trivial work | `references/fixing.md` |
| Product, feature, or scope decision | `references/design.md` |
| Writing, changing, or keeping a test | `references/testing.md` |

Languages covered in `references/`: rust, java, go, c, python, bash, zig,
typescript, csharp, kotlin, swift, sql, haskell. Rule numbers there refer
to the continuous list. When working in a language not covered, add a
`references/<lang>.md` (idioms or substitutes, per rule) rather than
bending an existing file.
