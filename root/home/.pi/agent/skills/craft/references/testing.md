# Testing doctrine

The operator's testing doctrine. Read when writing, changing, or keeping a
test. Source: extracted from the knowledge base 2026-12-02; amended
2026-12-15 with the two-edit check and the no-bad-test rule.

## Core principles, in order

1. **Test behavior, not implementation.** A test is a claim about what
   callers observe through the public interface: return values, errors,
   state they can read back, effects on outside systems. Judge each test
   against two imagined edits:

   - **Break the behavior** -- a wrong value, a skipped or doubled
     effect. The test must fail. The usual causes of a silent pass: a
     loose assertion, an expected value computed by the code under test,
     an assertion on data the test built itself.
   - **Change only the internals** and keep every observable result. The
     test must pass. If it fails, it is pinned to the implementation.

   Keep a test that catches the first edit and survives the second.
   Rewrite or delete the rest. Derive expected values from the
   requirement, never from the code under test. A call to an internal
   helper is not behavior; what an external service receives is.

2. **Zero tolerance for flaky tests.** Intermittent failures are broken
   code, not bad luck. Tests are deterministic and idempotent, or they do
   not merge.

3. **Tests are first-class citizens.** New features require tests before
   or alongside implementation.

4. **Quality over coverage.** Coverage is expected, but every business
   rule and user story gets a meaningful test -- not arbitrary metric
   padding.

5. **No shared state between tests.** Each test is isolated and runs in
   any order.

## Prefer no new test over a bad test

A bad test mostly asserts mocks, mirrors internals, depends on timing or
global state, needs expensive infrastructure for a small fix, or would
be deleted right after proving the fix. The agent will "fix" a mirroring
test to match wrong code, which is worse than having no test. Do not add
one just to satisfy a workflow; use the closest executable check instead
-- a targeted script, a reproduction command, a snapshot comparison, a
log assertion.

## Guardrails

- Never change a test to match a wrong implementation.
- Never weaken an assertion unless the expected behavior genuinely
  changed; say why.
- Keep a regression test focused on the defect; no unrelated fixture
  churn.
- Assert the error type callers branch on, not the message text.
- Pair a "this never happens" claim with the case where it does happen.

## Scope by test type

- **Unit tests: pure functions only** -- business rules, edge cases,
  error conditions, all branches. No mocks needed; milliseconds fast.
  Components with side effects are NOT unit tests.
- **Integration tests: the seams** -- API calls, DB operations, component
  wiring. Mock the outside world, not the code under test.
- **End-to-end: the user path, sparingly.** A few critical flows, not a
  mirror of the unit suite.
