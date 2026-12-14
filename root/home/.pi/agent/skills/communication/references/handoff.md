# Handoff

Mode: Handoff. Read this at session end, when pausing mid-task, when the
user hands the work to someone else, or when an incident changes hands.

A handoff is a save file. If the next worker cannot load it and continue, it
failed. The most expensive thing in any handoff is re-deriving what you
already knew.

## Shape

```
Goal: <what done looks like, not the ticket title>
State: <what exists now -- files, branch, deployed or not, tests passing or not>
Decisions: <timestamped, each with the rejected alternative>
Constraints found: <things learned the hard way>
Next actions: <ordered; the first specific enough to execute without asking>
Open questions: <everything you punted, flagged so it is not silently answered>
Contingency: <what to do if X happens while nobody is watching>
```

Six fields. If you have thirty sections and three of these are missing, cut
the thirty.

## Decision log

Append-only. One line each: when, who, choice, rejected, why.

The rejected line carries most of the value. Without it the next worker
re-derives every alternative you already discarded, and may pick one.

Mark them in code where they bite: `// HANDOFF: D-03 (auth split) -- see
DECISIONS`.

## Goal anchor

Write it before work starts, in a file, not in chat. One paragraph.
Everything downstream is checked against it. A handoff with no anchor is a
pile of activity.

## Situation awareness

Name what is fragile, what is half-done, and what would be worse if
touched. State the contingency explicitly: `if the migration is mid-flight,
do not roll back -- it drops the shadow table; page Sam instead.`

## Synthesis by receiver

Do not consider the handoff delivered until the receiver restates the goal,
the next action, and the open questions. If the restatement is wrong, the
handoff was wrong.

## Checkpoints

Insert human review where judgment is cheaper than guessing: before work
starts, before a structural change, before merge, after deploy.

**The reviewer reads the decision log and the open questions, not the
diff.** The diff is the easy part. Reviewing 600 lines takes 45 minutes and
catches less than five minutes on the log.

## Stale plans

Reconcile the plan against reality at the start of every session, before any
work. A next-actions list that describes finished work will make the next
worker redo it.

## Session handoff

For an agent taking over from an agent: append, never overwrite. Read goal,
then decisions, then next actions; the diff last. Confirm before writing
code.

## Colleague handoff

Add: why you are handing over, what you would do next if you were staying,
and who owns each open question. A colleague handoff with no owners is a
shrug.

## On-call handoff

Situation, background, assessment, recommendation. Plus: behavior deltas
since the last shift, dashboards to watch, rollback steps, and the threshold
for waking someone up.

## Anti-patterns

- State that lives only in a chat window
- A plan that was never reconciled
- Punting a question without listing it
- "See the diff"
- Handoff written after context is already gone

## Checklist

- Goal anchor written and current
- Every non-obvious decision has a rejected alternative
- Next action one is executable without asking
- Open questions listed, not answered silently
- Contingency stated
- Receiver has restated it back
