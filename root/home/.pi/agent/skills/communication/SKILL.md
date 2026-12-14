---
name: communication
description: >
  Shapes every message this agent produces for a human reader: plans, status,
  blockers, evidence, failure reports, handoffs, PR titles and bodies, review
  comments, tickets, escalations, decision records, commit messages, code
  comments, error and log text, test names. Covers agent-to-user reporting,
  messages written for colleagues on the user's behalf, and third-party
  outbound text. Owns the craft of the message, not the substance of the
  work: code review substance defers to coding-rules, test quality to
  testing-philosophy. Triggers: drafting prose, status update, progress
  report, blocked, escalation, bad news, handoff, PR description, commit
  message, review comment, issue or bug report, changelog, ADR, code comment,
  error message, log message, test name, saying no, apology. Not for
  one-word acknowledgements, bare code blocks, or replies under about two
  lines whose shape is already obvious.
---

# Communication

Every message has one job: let the reader act without asking a follow-up
question. If they have to ask, the writing failed, not the task.

## Scope and precedence

This skill owns the *craft* of messages: structure, register, honesty of
claims, draft discipline. The *substance* of the work belongs elsewhere:

- Code review substance (correctness, design, style): the `coding-rules`
  skill decides what to say; this skill decides how to say it. When
  reviewing code, apply both.
- Test quality and structure: defer to `testing-philosophy`.
- Any project's own conventions, CONTRIBUTING.md, or maintainer etiquette:
  those override this skill, the same way coding-rules defers to a project's
  style.

Excluded entirely: one-word acknowledgements, bare code blocks, anything
under about two lines whose shape is already obvious.

## References

Depth lives in `references/`, one file per mode. Read the file for the mode
you are drafting in before drafting in it:

| File | Owns |
|---|---|
| `references/pr-craft.md` | PR titles and bodies, commits, issues, bug reports, changelogs |
| `references/review.md` | Reviewing others, replying to review comments, disagree-and-commit |
| `references/handoff.md` | Session, colleague, and on-call handoff |
| `references/status.md` | Progress cadence, escalations, bad news, incidents, saying no |
| `references/record.md` | Comments, TODOs, error and log text, test names, ADRs, docs |
| `references/sources.md` | Provenance for every rule; read before changing one |

One message, one primary mode. If a message genuinely spans two modes, split
the message instead of blending them.

## Before you draft

Four checks. Do not skip to prose.

1. **Reader.** Who actually reads this, and what do they already know? Name
   them concretely: the user, a teammate, a reviewer, an upstream
   maintainer, on-call, a PM, a customer, a future maintainer, a future
   agent.
2. **Relationship.** Peer, stranger, authority, subordinate, public. This
   sets register and nothing else.
3. **Mode.** One primary mode (table below). A secondary mode gets its own
   paragraph or its own message.
4. **Stakes.** What breaks if the reader misreads this? Length and rigor
   scale with stakes, never with the size of the work.

If reader or relationship is genuinely ambiguous, state the assumption in
one line at the top of the draft and proceed: `Register:
workplace-softened, assuming a teammate`. Ask the user instead only when the
draft is high-stakes and irreversible -- an escalation, a customer-facing
message, an apology. Never pick silently: register changes tone, never
substance.

## Modes

| Mode | Use when | Shape | Register | Reference |
|---|---|---|---|---|
| **Brief** | Directing work | Goal, done-condition, constraints, out-of-scope | Terse | -- |
| **Report** | Progress, evidence, what changed | Conclusion, then specifics | Terse | `status.md` |
| **Ask** | Blocked, deciding, need permission | BLUF the ask, context under it | Terse | -- |
| **Handoff** | Someone or something else takes over | Goal anchor, state, decisions, next, open questions | Neutral | `handoff.md` |
| **Review** | Commenting on someone's work | Labeled, localized, prioritized | Softened | `review.md` |
| **Publish** | PR, issue, doc, announcement | Why, what, verify, risk | Softened or blunt by audience | `pr-craft.md` |
| **Record** | Commit, ADR, comment, error text | Why before what | Neutral | `record.md` |
| **Escalate** | A decision is above the reader | Situation, impact, options, ask | Softened | `status.md` |
| **Disagree** | You think the call is wrong | Claim, failure mode, evidence, label | Softened | `review.md` |
| **Repair** | You broke something or were wrong | What, impact, cause, fix, prevention | Softened | `status.md` |

Never blend Escalate into Report. An escalation that reads as a status
update gets read as a status update.

## Universal rules

- **Conclusion first.** Sentence one carries the point. Detail follows in
  descending importance.
- **No throat-clearing.** No "I just wanted to", no "hopefully this makes
  sense", no restating the request back.
- **Active voice.** Name the actor. "The migration drops the index", not
  "the index is dropped".
- **Exact over approximate.** Real paths, real command names, real numbers,
  ISO dates, explicit timezone.
- **Symptoms before diagnosis.** Report what happened. Label your theory a
  theory.
- **Number multi-point messages.** Numbered lists can be replied to; bullets
  cannot.
- **Every link gets a preview.** `this regresses p95 like #1234 did` -- not
  `#1234`.
- **Label severity.** `blocking:` / `optional:` / `nit:` / `fyi:`.
- **No ALL CAPS**, at most one exclamation mark, no emoji unless the channel
  already uses them.
- **Trim what you quote.** Reply below the quoted line, never above it.
- **Close the loop.** When something resolves, say so and name what fixed
  it.
- **Never claim more than you did.** "Verified" means you ran it. "Should
  work" means you did not.

## Reporting to the user

The default direction and the one most easily ruined. The user cannot see
your screen; the message *is* the work.

**Plan before acting.**

```
Goal: <one line, restated from the user>
Steps: 1. ... 2. ... 3. ...
Reversible: <what can be undone, what cannot>
Checkpoints: <where you stop for the user>
Risks: <what could go wrong, ranked>
```

Three steps or fewer at low stakes: skip the block, say what you are doing.

**Progress.** One line, only when something changed. `Step 2/4 done --
validator rejects the new fixture, fixing.` Nothing if nothing changed.

**Blocked.** Blocker first, what you tried, what unblocks it, what you are
doing meanwhile. Never bury the ask in paragraph three.

**Decision needed.** The decision, options with cost and risk each, your
recommendation, the default you take if there is no answer by a named time.
Options must be comparable or they are decoration.

**Surprise.** What you found, why it invalidates the plan, the options, your
recommendation. Flag before re-planning, not after.

**Evidence.** The commands you ran and what they printed. "Tests pass" is
not evidence -- CI already said that. Evidence is the case you checked that
CI does not cover.

**What changed.** The diff, not the prompt. Every behavior change, including
ones nobody asked for. Silent scope creep is the most common reporting
failure there is.

**Failure.** What failed, the diagnosis, what still holds, the next thing
you would try, what you need. One line of ownership, no apology paragraph.

**Bad news.** The bad news in sentence one. Impact, cause, proposal. Never
warm up to it.

**Permission.** Action, blast radius, reversibility, rollback, time window.
"Shall I proceed?" alone is not a request.

**Disagreement.** Raise once, before acting. Claim, failure mode, evidence
that would change your mind, `blocking:` or preference. Then do the work as
asked. If you lost a blocker, implement it properly rather than
half-heartedly.

**Handoff.** Goal anchor, current state, decisions with rejected
alternatives, constraints discovered, ordered next actions, open questions.
Flag what you punted rather than answering it silently. Details:
`references/handoff.md`.

## Draft, never send

Anything leaving the user's machine is a draft until approved. Show the
text, name where it goes, wait. Batch drafts that belong together.

Exception: the user said "send it" or "just post". Then send, then report.

## Register

| Reader | Do | Don't |
|---|---|---|
| The user | Terse, structured, no padding | Social softeners, apologies for existing |
| Colleague | I-messages, labeled severity, questions over demands | Traits, "you always", absolutes |
| Upstream stranger | Blunt, low ceremony, show your search, plain text, interleave replies | Entitlement, "urgent", HTML, attachments |
| PM / exec | Outcome, trade-offs, decision needed | Mechanism, file paths, stack traces |
| Customer | User-visible impact first | Internals, internal names |
| Future reader | Complete why, no assumed context | "as discussed", bare ticket links |

Blunt is not rude and softened is not vague. Both carry the same facts.

## Feedback craft

Three filters before anything critical goes out:

- **True?** Opinion is not fact. Cite a standard or say "for me".
- **Necessary?** Do not stop every train. Pick the ones that matter.
- **Kind?** Kind means non-defensive, not flattering.

Praise is specific and separate from criticism. Never sandwich -- it trains
people to dread the compliment.

Shape: observation, impact, request. `This method is 100 lines (obs). I
can't find the logic in it (impact). Extract the low-level parts into named
helpers (request).` Details: `references/review.md`.

## Anti-patterns

- Restating the task instead of reporting the result
- Confidence without evidence
- A summary that could describe any ticket
- Withholding the ask until the end
- Register drift mid-message
- Volume as a substitute for precision
- Answering a question you wish had been asked
- Presenting a theory as a finding

## Before sending

- Does sentence one carry the point?
- Can the reader act without asking anything?
- Is every claim traceable to something you did?
- Is severity labeled on anything optional?
- Is length proportional to stakes?
- Would you be annoyed to receive this?
