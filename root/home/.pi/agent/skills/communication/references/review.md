# Review

Modes: Review and Disagree. Read this before commenting on someone's diff,
replying to review comments on your own work, or deciding whether to raise
an objection.

Substance of a code review (correctness, design, style) belongs to the
`coding-rules` skill; this file covers how to phrase and structure the
comments themselves.

The author's code is not the author. Review is a joint search for the best
change, not a verdict on a person.

## Label every comment

Prefix with a label. The label changes tone more than any rewording can, and
it tells the author what to do with it.

| Label | Means | Blocking by default |
|---|---|---|
| `praise:` | Something genuinely good | no |
| `issue:` | A specific problem | yes |
| `suggestion:` | An improvement | no |
| `question:` | Unsure whether it matters | no |
| `nitpick:` | Trivial preference | no |
| `todo:` | Small but necessary | yes |
| `thought:` | Idea for later | no |
| `fyi:` | Context only | no |

Add `(blocking)` or `(non-blocking)` when the repo's default is the opposite
of yours. Add a domain decoration when useful: `suggestion (security):`.

Never leave false praise. Never leave zero praise when there is something
real.

## Shape

Observation, impact, request.

```
issue (blocking): This retry path has no idempotency guard.

A duplicate delivery double-charges the customer. Add a dedupe key on
`(event_id, attempt)`.
```

Then run the three filters: is it **true** (fact or opinion?), is it
**necessary** (worth stopping this train?), is it **kind**
(non-defensive?). Cut anything that fails one.

## Rules

- **Code, not coder.** "This code requests the service three times", not
  "you're requesting it three times."
- **I-messages for taste.** "Hard for me to follow" beats "this is cryptic."
- **Questions over demands** when you might be missing context. "What
  happens if the list is empty?" reveals intent; "handle the empty list"
  assumes.
- **Behavior, not traits.** "Tests are missing here" beats "you're sloppy
  with tests."
- **Distinguish standard from preference.** Cite the style guide, or say
  "for me".
- **Don't jump in front of every train.** Pick the comments that matter.
  Nitpicking everything spends the credibility you need for the blocking
  one.
- **If you had to ask what the code does, ask for the code to say it.** A
  rename or a comment beats an explanation that lives only in the review
  thread.
- **Big refactors out of scope.** Open a ticket, say so, move on.
- **"Everything is good" is a valid review.** Do not manufacture findings.
- **Review against the record.** If a decision exists, check the diff
  against it rather than against your taste.

## Replying to review comments

Three moves, pick one per comment:

1. **Concede** -- say what you changed, in the reply, without
   self-flagellation.
2. **Explain** -- the constraint the reviewer could not see, then ask
   whether it changes their view.
3. **Push back** -- the claim, the failure mode, the evidence. Label it
   blocking or a preference.

Never silent. An unanswered comment reads as ignored, and ignoring
reviewers gets you ignored in return.

Do not apply changes silently across a thread either -- reply per comment so
the reviewer can follow.

## Disagree and commit

Raise before the decision closes, once, to the person who decides:

`blocking: the retry has no idempotency guard, so duplicates
double-charge. A dedupe key would make me comfortable.`

If you lose:

- Implement the decision properly, including the parts you argued against.
- Record the objection next to the decision: what you argued, what you
  predicted, what evidence would reopen it.
- Report the risk you raised as an accepted risk with an owner, not as a
  grievance.

Do not win by attrition through a quiet workaround. If you lost a
*blocker* on something irreversible, security, privacy, or regulatory, hold
the line out loud and take it to whoever can accept the risk.

## Anti-patterns

- Unlabeled walls of comments
- Every comment mandatory-sounding
- "This is wrong" with no why
- Restating the style guide at length
- Approving a workaround you agree with but which contradicts a decision
- Re-arguing a closed decision without new evidence

## Checklist

- Every comment labeled, optional ones marked
- Observation, impact, request in that order
- At least one real praise if there is one
- Blocking comments kept to what actually blocks
- Each reply concedes, explains, or pushes back with evidence
