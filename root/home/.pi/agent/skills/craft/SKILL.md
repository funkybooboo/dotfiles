---
name: craft
description: >
  The operator's coding and testing doctrine: naming, style, types,
  invariants, error paths, and the discipline for fixing, verifying, and
  building -- Rust's correctness discipline generalized to all languages.
  Style: snake_case
  variables, camelCase verb functions, PascalCase types, ALL_CAPS
  constants, 4-space indent, explicit types, max 3 nesting levels, SRP,
  DRY/KISS/YAGNI. Rules: make illegal states unrepresentable, parse don't
  validate, newtype distinct meanings, immutability by default, errors as
  values, Option over null, exhaustive matching, no hidden state machines,
  quick fixes are harmful, prove work against the real artifact, build
  rerunnable tools for non-trivial work, why-only comments. Per-language
  idioms and substitutes in references/<language>.md; testing doctrine in
  references/testing.md. Defaults for the operator's own projects; existing
  project style guides and norms override them where the operator is not
  the owner. Use when writing or reviewing any code or test, or when fixing
  a bug. Triggers: writing code, code review, naming, style, design a type,
  model data, error handling strategy, state machine, enum vs booleans,
  newtype, RAII, exhaustive switch, refactor, debugging, quick fix, root
  cause, verification, build a tool or script, comments, writing tests, test
  review, flaky tests, coverage.
---

# Programming rules

The operator's coding doctrine: how code looks (style, naming) and how code
is shaped (types, invariants, error paths). The rules apply in any language;
the per-language idioms (or the substitute when the language can't enforce a
rule) live in `references/` -- read the file for your language before writing
or reviewing code in it. Source: session transcript 2026-12-10; its rules
were numbered 2-28 (rule 1 lived in an earlier batch) and are renumbered
here as 1-27.

The unifying theme: **push correctness as early in the pipeline as you can**
-- from production incident to test to type error to "won't compile." Rust's
actual gift is that it makes the last category cheap.

Read `references/<language>.md` for your language before writing or
reviewing code in it, and `references/testing.md` when writing, changing,
or keeping a test.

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

When this skill conflicts with a project's established conventions, the
project wins; flag the conflict to the operator instead of silently picking
a side.

## Style and naming

Mechanical rules that apply to every line (absorbed from the
coding-conventions skill, extracted from the knowledge base 2026-12-02):

- Variables: snake_case (`user_id`, `is_logged_in`); functions: camelCase,
  always a verb (`fetchUserData()`); types/classes: PascalCase nouns
  (`UserProfile`); constants: ALL_CAPS_WITH_UNDERSCORES (`MAX_RETRIES`)
- Booleans: question-based (`is_valid`, `has_items`, `can_retry`); ints:
  contextual suffixes (`_id`, `_count`, `_size`); floats: unit or meaning
  suffixes (`_ms`, `_percent`, `_amount`)
- Lists: plural nouns (`users`, `log_entries`); maps: `user_by_id`
- File and folder names: snake_case or dash-case; test names:
  `functionName_whenCondition_expectedResult`
- Indentation: 4 spaces, no tabs; semicolons where the language has them;
  explicit types where the language allows
- Max 3 levels of nesting -- refactor anything deeper; one concept per
  function, one concept per class (SRP)
- DRY: extract common behavior. KISS: simpler is better. YAGNI: never build
  ahead of need

(Immutability is rule 7's territory: `const`/`final` by default, mutation
the deliberate act.)

## Modeling the data

1. **Make illegal states unrepresentable.** Don't validate at the boundary and hope; encode the invariant in the type. A `(String, bool)` for "email + verified" lets you write "unverified email." An enum of `Unverified(String) | Verified(Email)` cannot. In any language: prefer a sum type, a class hierarchy, or a tagged record over a bag of nullable fields with a comment saying which combinations are valid.

2. **Parse, don't validate.** A validator returns `bool` and throws the knowledge away; a parser returns a narrower type that carries the proof. Turn `str` into `Port` once, at the edge, and everything downstream gets to stop checking.

3. **Newtype everything that shares a representation but not a meaning.** `UserId` and `OrderId` are both `u64`; so are dollars and cents. The compiler is free. In C, Python, TS: wrap them, or you *will* pass the wrong one eventually.

4. **One variant per axis of variation, not a boolean per axis.** Three booleans is eight states, six of which are nonsense. Rust's `enum` makes the valid subsets exhaustive; the equivalent discipline works anywhere.

5. **Structure beats comments.** A comment describing a constraint is a bug report from your past self about the type being too loose.

## Ownership, mutation, and scope

6. **Aliasing XOR mutability.** Either many readers or one writer. Enforce it socially if not by compiler: shared state that anyone may mutate at any time is where the bugs live.

7. **Make immutability the default and mutation the deliberate act.** `let` vs `let mut` is a one-word tax on the *exception*, not the rule. Mirror it: `const`, `final`, frozen dataclasses, readonly properties, copy-on-write.

8. **Deterministic destruction.** RAII/Drop means a resource's lifetime is a lexical fact, not a GC lottery. Acquire in a constructor, release in a destructor / `defer` / `with` / context manager. Never rely on a finalizer for anything with a deadline.

9. **Don't outlive your references.** Lifetimes are just "who is responsible for keeping this alive, and until when." Write it down in any language: this object owns that buffer, this callback must not outlive that connection.

10. **Borrow, don't clone.** Copying to dodge a design problem hides the coupling. When you clone in Rust, ask why -- the same question applies to deep-copying in Python.

## Errors and absence

11. **Errors are values, not control flow.** `Result<T, E>` forces the caller to acknowledge. Exceptions make the happy path readable and the failure path invisible; either way, the rule is: every failure mode is part of the signature.

12. **`Option` over null.** Null collapses "absent" and "present but empty" and "uninitialized." Make absence a distinct type and the compiler makes you handle it.

13. **Don't swallow errors.** `let _ =` and bare `except: pass` are the same crime. Propagate with `?`, or handle deliberately.

14. **No implicit conversions.** Rust has almost none, and the ones it has (deref coercion) are the most confusing part of the language. In JS/Python, `"1" + 1` bugs are the price of convenience; pay it consciously.

## Control flow and totality

15. **Exhaustive matching.** `match` on an enum must cover every variant, and adding a variant breaks every match site -- which is a feature. Mirror it with sealed types, discriminated unions, or `assert_never`.

16. **Total functions where you can, partial ones where you must, and name the difference.** `unwrap` is a documented lie about totality. Prefer functions that return a value for every input.

17. **No hidden state machines.** If behavior depends on a mode, make the mode a type parameter (`Connection<Handshaking>` vs `Connection<Ready>`) so illegal transitions are compile errors rather than runtime panics.

## Concurrency

18. **Encode thread-safety in the type system.** `Send`/`Sync` mean "the compiler checked that sharing this is safe." The general rule: a value's sharing policy is part of its type, not its documentation.

19. **Channels over shared memory.** Message passing makes ownership transfer explicit and removes the aliasing question entirely.

20. **Data races and logic races are different problems.** Rust eliminates the first and is honest that it cannot touch the second. Don't confuse "it compiles" with "it's correct."

## Boundaries and escape hatches

21. **Localize the unsafe.** `unsafe {}` blocks are small, audited, and carry a `// SAFETY:` comment stating the invariant. Every language has unsafe code -- FFI, reflection, `eval`, raw pointers, `# type: ignore`. Confine it to a thin layer with a safe face.

22. **Private by default.** Rust items are module-private until `pub`. Mirror it: don't export until something needs it, because every public symbol is a promise.

23. **Traits are contracts, and small ones compose.** Prefer `Read` + `Write` to one `IOStream`. Narrow interfaces generalize; broad ones calcify.

## Tooling and culture

24. **The compiler is a collaborator, not an adversary.** Rust's error messages teach. Treat warnings as errors in CI; make the fast feedback loop the default.

25. **Formatting is not a debate.** `rustfmt` ended the style war by fiat. Adopt a formatter, then never discuss it again.

26. **Fearless refactoring is the actual payoff.** All of the above exist so that changing a type ripples correctly through the codebase. If your language can't do that, the compensating discipline is a strong test suite at every seam.

27. **Zero-cost abstraction.** Don't pay at runtime for what the compiler can resolve at build time -- but more importantly, don't let "it's just an abstraction" excuse a slow design.

## Fixing, verifying, and building

28. **Quick fixes are considered harmful.** A patch at the symptom hides the class. Trace each defect to the first place the system went wrong and fix it there; ask why until the answer is a wrong decision in the code. A guard, retry, swallowed error, or clamped value is a fix only when the state it handles is legitimate -- otherwise it hides the bug. Then fix the pattern, not the instance: every place with the same fault.

29. **Prove it works.** Verify against the real artifact: run the feature, read the actual value, inspect the diff. "It compiles," self-reports, file mtimes, and cached output do not count. When a check fails, suspect the observation method before the system. Script the check when you can -- a deterministic script that reruns the comparison beats a one-time look.

30. **Build the lever.** For non-trivial repeated work (a sweep, migration, bulk edit, recurring check), build the committed, rerunnable tool that does or proves it -- codemod, script, generator -- instead of doing it by hand. The bar is triviality, not repetition: skip the tool only for a couple of obvious edits. Do the first unit by hand, build the tool, prove it by rerunning on that unit, commit it. The tool is the artifact a reviewer reruns.

31. **Sequence verifiable units.** Break multi-step work into small units that each end in a check, and do not advance until the current one is green. Deliver in the order that proves the work: the failing test first, then the fix; the deletion before the reshape; the baseline before the treatment.

32. **Comments are why-only.** Narration, justification, and notes-to-future-agents are the same defect class as unsolicited markdown files: they go stale and enforce nothing. Delete them; let the code carry what they said (rule 5). A comment survives only when it states a non-obvious why -- a `// SAFETY:` invariant, a workaround with its reason and expiry. If the fix is structural, use only the structural fix; the comment is the symptom.

## What doesn't generalize, honestly

The borrow checker needs affine types and no GC; you can't retrofit it onto Python or Go. `Send`/`Sync` need a real type system. Move semantics change the meaning of assignment. So the *spirit* transfers everywhere, the *enforcement* mostly doesn't -- which means in other languages these become review checklist items and convention rather than compile errors. That's a real loss, and pretending otherwise is how you get cargo-cult Rust in TypeScript.

## Substitutes where the compiler can't help

The pattern in the weak column is always the same: **move the guarantee from compile time to the earliest runtime point, and make the failure loud.** A `panic("update me")` beats a silently wrong branch. A `Validate()` in the constructor beats a comment. That's the whole translation layer.

| Rule | Strongest enforcement | Weakest | What you substitute |
|---|---|---|---|
| 1. Illegal states | Rust, Haskell, Zig, TS | Go, C, Bash | Unexported fields + constructor validation |
| 3. Newtype | Rust, Haskell, Zig | Go, Python, Bash | Named types + review |
| 6. Aliasing XOR mutability | Rust | everything else | Immutable defaults, `-race`, frozen |
| 8. Deterministic destruction | Rust, Zig, C++ | Go (partial), Python | `defer`, `with`, `using`, `trap` |
| 11. Errors as values | Rust, Zig, Haskell | Go (visible but untyped) | `Result`, `!T`, status enums |
| 15. Exhaustive match | Rust, Zig, Haskell, TS, Java, Kotlin, C# | Go, C, Bash | `default: panic`, `assert_never`, `never` |
| 21. Localized unsafe | Rust | everyone | One FFI/reflection layer with a safe face |

And the reverse lesson, which the Rust people need to hear: Go's `defer` beats Rust's manual drop-order reasoning, Zig's `errdefer` is better than both, Python's `with` is more readable than any of them, and SQL's `CHECK` constraints are a data-modeling tool Rust doesn't have an equivalent for. Steal in both directions.

## Per-language references

Before writing or reviewing code in a language, read `references/<lang>.md`:
`rust`, `java`, `go`, `c`, `python`, `bash`, `zig`, `typescript`, `csharp`,
`kotlin`, `swift`, `sql`, `haskell`. Rule numbers there refer to this list.
The list is meant to grow: when working in a language not covered, add a
`references/<lang>.md` (idioms or substitutes, per rule) rather than bending
an existing file.
