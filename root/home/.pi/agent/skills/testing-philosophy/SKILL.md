---
name: testing-philosophy
description: >
  The operator's testing doctrine (extracted from the knowledge base
  2026-12-02). Use when writing or reviewing tests: what to test, how to
  structure them, and the standards they must meet. Triggers: writing
  tests, unit tests, integration tests, test review, flaky tests,
  coverage, test philosophy.
---

# Testing Philosophy

Core principles, in order:

1. **Test behavior, not implementation.** Tests must survive
   refactoring -- assert inputs and outputs, never internals.
2. **Zero tolerance for flaky tests.** Intermittent failures are
   broken code, not bad luck. Tests are deterministic and
   idempotent, or they do not merge.
3. **Tests are first-class citizens.** New features require tests
   before or alongside implementation.
4. **Quality over coverage.** Coverage is expected, but every
   business rule and user story gets a meaningful test -- not
   arbitrary metric padding.
5. **No shared state between tests.** Each test is isolated and
   runs in any order.

## Scope by test type

- **Unit tests: pure functions only** -- business rules, edge
  cases, error conditions, all branches. No mocks needed;
  milliseconds fast. Components with side effects are NOT unit
  tests.
- **Integration tests: the seams** -- API calls, DB operations,
  component wiring. Mock the outside world, not the code under
  test.
- **End-to-end: the user path, sparingly.** A few critical flows,
  not a mirror of the unit suite.
