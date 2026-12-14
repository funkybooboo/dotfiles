# Record

Mode: Record. Read this before writing durable text -- code comments,
TODOs, error and log messages, test names, identifiers, ADRs, README and
CONTRIBUTING -- anything that will outlive the conversation.

The reader is a stranger, months out, with no context and no ability to ask
you. Write for them.

## Code comments

Comment the **why**, never the what. Delete any comment that restates the
line below it.

| Bad | Good |
|---|---|
| `// increment i` | `// skip the header row -- it's re-emitted by the writer` |
| `// retry` | `// 3 attempts: the vendor's 429 clears in ~2s and longer waits trip their WAF` |

- Explain the non-obvious constraint, the workaround, the surprise.
- Link the issue for anything ugly: `// workaround for #1234, remove when
  v3 lands`.
- If the code needs a paragraph, that is a signal to rename something.
- Comments go stale silently. When you change behavior, change the comment
  in the same commit.

## TODOs

Owner and condition. `TODO(sam): drop this when the v2 endpoint ships` --
not `TODO: fix later`.

## Error messages

Three parts: what broke, what to do, and a stable identifier.

```
Config parse failed at line 12: unknown key "retries" (CONFIG_UNKNOWN_KEY).
Valid keys: attempt, backoff. See docs/config.md.
```

- User terms, not internals.
- Always say the next action, even if it is "report this with the ID".
- No blame: not "you entered an invalid key" -- "unknown key".
- Quote the offending value. Never truncate it without saying so.
- Never swallow the identifier. It is the only thing that makes the report
  searchable.

## Log messages

- Stable, searchable prefix: `webhook.retry scheduled event=... attempt=2`.
- Structured over prose where the sink supports it.
- Right level: debug for mechanism, info for state change, warn for
  recoverable surprise, error for something a human must read.
- Never log what is already in a stack trace.
- No secrets, no full payloads.

## Test names

State behavior, not mechanism. `rejects_expired_token_with_401`, not
`test_validate_2`. Use given/when/then when the suite allows it. A failure
line should tell you what broke without opening the file. (What to test in
the first place belongs to `testing-philosophy`; this covers naming.)

## Identifiers

Full words. Domain language, not abbreviations only you know.
`articleIsOutOfStock` beats `a.state == INACTIVE`. A name is a comment that
cannot go stale.

## Decision records

```
# <decision as a choice>
Status: accepted | superseded
Owner: <one name>
Chosen: <what>
Rejected: <each option, and why>
Consequences accepted: <the costs, on purpose>
Reopen criteria: <evidence, not discomfort>
Dissent: <who argued what, what they predicted, what would prove them right>
Follow-up: <date to compare reality against this record>
```

Reopen criteria name evidence: a benchmark, a threat-model finding, a
regulation, a measured need. If the criteria are vague, every opinion
reopens it. If they are unreachable, the record freezes a mistake.

## Docs

A change that alters behavior without touching the doc that describes it
makes docs wrong from merge. Docs change in the same PR or they never
change.

README answers: what is this, who is it for, how do I run it, what does it
not do. CONTRIBUTING answers: how to build, test, and submit, and what gets
rejected.

## Anti-patterns

- Comments that echo the code
- `TODO: fix later`
- Error text with no next action or no ID
- Log lines that cannot be grepped
- `test_foo2`
- ADR with no rejected options
- Reopen criteria like "if it becomes a problem"

## Checklist

- Reader is a stranger with no context
- Every claim about the future has a condition or an owner
- Errors name the fix
- Logs are searchable
- Behavior changes carry their doc change
