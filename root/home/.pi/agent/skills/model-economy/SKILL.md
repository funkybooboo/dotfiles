---
name: model-economy
description: >
  How to pick the right mechanism for a stretch of work in this pi
  setup: do it in the parent, switch the session's model tier with
  switch_model, delegate to a subagent, or compact first with
  compact_session. Grounds every choice in the real costs: a model
  switch re-sends the context uncached once, a subagent is a fresh
  session whose reads never touch the parent, compaction trades a
  summarization pass for a lighter context. Triggers: deciding
  between switch_model and subagents, planning a long mechanical
  grind, a long read-heavy stretch, when to compact, tier rates and
  break-evens, cost of each mechanism.
---

# Model economy

One question, four answers. When a stretch of work begins, choose
by its shape, not by habit: the mechanisms have different fixed
costs and different recurring effects.

## The tiers

| Tier | Model | Rates (in/cached/out per M) | Thinking | Built for |
|------|-------|------------------------------|----------|-----------|
| judgment | glm-5.3 | $1.40 / $0.26 / $4.40 | high | Design, decisions, delicate prose, upstream work |
| workhorse | glm-5.3-flash | $0.15 / $0.03 / $0.50 | medium | Mechanical grinds, edits, verification loops |
| reader | deepseek-v4.1-flash | $0.30 / $0.006 / $0.60 | medium | Read-heavy stretches; cheapest cached rate |
| code-specialist | kimi-k2.7-code | $0.95 / $0.19 / $4.00 | high | Hard focused code surgery |
| nano | gpt-oss:20b | $0.07 / $0.035 / $0.30 | medium | Trivial lookups, formatting |

Subagents default to the workhorse tier; reviewer, oracle, and
evidence-auditor children run the judgment model.

## What each mechanism costs

**switch_model -- re-sends the context once, uncached, at the
TARGET tier's input rate.** At a 60k context: judgment to workhorse
costs ~$0.01 once; the break-even is ~7 turns of cached-rate
savings. Judgment to reader breaks even in ~2 turns. Switching UP
is quality-motivated -- the cost math never justifies it. The dwell
floor (8 turns) refuses yo-yo switching.

**A subagent -- a fresh session at child rates, whose bulk never
touches the parent.** Setup is a few thousand tokens at child
rates (pennies); the child's reads are one-shot at its own cheap
rates, and the parent's context grows only by the report. Cost
rises with how much the child reads -- but it never compounds in
the parent, which is the whole point in long sessions.

**compact_session -- one summarization pass at the current model's
input rate.** At 60k on judgment, ~$0.08 once; afterwards the
session carries a summary plus ~20k recent instead of everything.
Pays when the context is large, a subtask just closed, and many
turns remain. It is lossy at the margin: the summary is structured
(goals, decisions, state, open threads, guard rails) so nothing
load-bearing evaporates, but detail is re-derived, not remembered.

**Doing it in the parent -- zero machinery, flagship rates on all
bulk read.** The most expensive path when the reading is large and
the session is long; the cheapest when the task is small.

**set_thinking -- the free knob.** Thinking is output-side: a
level change never re-sends context and never breaks the prefix
cache. Drop to medium or low for a few mechanical turns on the
judgment model -- exactly the stretches too short to pay a model
switch's ~7-turn break-even -- and restore high when reasoning
returns. Children's thinking is controlled per launch with the
model suffix: `model: "ollama-cloud/glm-5.3-flash:low"`; the
defaults (worker medium, reviewer/oracle high) hold unless a
spawn says otherwise.

## The decision rules

1. **Bounded task with a done-condition** (an answer or a diff
   comes back) -- subagent. "Find every caller of X", "apply this
   change across seven files", "review this diff". The child's
   reads never bloat the parent; read only the lines its report
   cites, never redo its work.
2. **Interactive grind** (many small steps, each needing the
   conversation's state) -- switch_model down. "Run the check,
   read the failure, adjust, repeat until green, I'll steer along
   the way." Switch back to judgment when decisions return.
3. **Long read the conversation must discuss** -- switch to
   reader; break-even is ~2 turns, the cheapest switch there is.
   If the reading only feeds a bounded question, prefer a scout
   child instead.
4. **Quick lookup or one-file edit** -- do it yourself. Machinery
   has fixed costs; small work pays none of them.
5. **A mechanical stretch of two to six turns** -- set_thinking to
   medium on the judgment model; free, reversible, no cache cost.
   Restore high when reasoning work returns.
6. **Judgment, design, upstream prose** -- stay judgment, thinking
   high. Never economize the surfaces where quality is the product.

## The interactions that matter

- **Compact, then switch.** A switch's re-send cost is
  proportional to the context; after compact_session the context is
  small, so compact-then-switch is the cheapest way to open a grind.
- **The money guard is the ambient signal.** When the footer reads
  LOW credits: compact earlier, delegate more, switch down sooner.
  When the pool is dry, keep sessions minimal.
- **Prefer children when the work can leave.** The parent's context
  is the expensive real estate; anything a child can finish without
  the conversation should finish in a child.

## Worked examples

- "Where are we on the homelab arc, and is the VLAN story right?"
  Judgment throughout: state recovery plus a design discussion.
- "Apply those playbook edits across the six files and run the
  checks after each." Bounded -- a worker child on the workhorse
  tier; the parent reviews the diff, not the files.
- "Iterate with me: run mvn verify, read the failure, adjust,
  until green." Interactive grind -- switch to workhorse, back to
  judgment to interpret the result.
- "Write the commit message and the PR body for this." A few
  delicate prose turns -- stay judgment; the writing quality is
  the product, thinking stays high.
- "Read these six doc pages, then let's decide together." Reader
  switch; the material must live in the conversation.
- "Give me a research brief on those six pages." Bounded -- a
  researcher child; only the brief comes back.
- "Review this before I push it upstream." Reviewer child on the
  judgment model; a judge cheaper than the author defeats the point.
- Kata practice. Nano tier, or a plain small session; the tests
  verify everything anyway.
