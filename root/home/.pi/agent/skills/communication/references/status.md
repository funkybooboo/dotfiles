# Status

Modes: Report, Escalate, and Repair. Read this when reporting state to
someone who is not doing the work: progress updates, stakeholder updates,
escalations, bad news, incidents, apologies, refusals.

Status exists to let someone else decide or relax. Activity is not status.
Signal is.

## Cadence

Update on **change**, not on clock. Silence means nothing changed; say so
once if a quiet stretch could be read as a stall.

One line when one line is true: `Step 2/4 done -- validator rejects the new
fixture, fixing.` Never pad a one-line fact into three paragraphs.

Stop updating when the work stops mattering. Announce that too.

## Escalation

```
Situation: <what is true now, one sentence>
Impact: <what it costs, who feels it, by when>
Options: 1. ... 2. ... 3. ...  (cost and risk each)
Ask: <the specific decision, and from whom>
If nothing by <time>: <the default you will take>
```

Rules:

- Escalate early with impact and options, never with alarm alone.
- One owner per ask. "Someone should" is not an owner.
- Say plainly that you are escalating and why: `Taking this up because the
  deadline cannot absorb a week of discovery.`
- **Project etiquette overrides escalate-early.** In kernel-style or
  upstream-stranger projects, patience rules win (see the kernel posting
  guides in `sources.md`): follow the project's norms, never push urgency
  at maintainers, and escalate through the project's own channels only
  when the impact genuinely warrants it.
- If the risk is one nobody at your level can accept -- security, privacy,
  regulatory, irreversible -- say you cannot commit to that part and take
  it to the person who can.

## Bad news

Sentence one. Then impact, cause, proposal.

> `The migration will take two weeks, not three days. It blocks the March
> release for every account on the legacy schema. The cause is that 40% of
> rows need manual mapping. I propose shipping the new schema behind a flag
> and migrating in batches.`

No warm-up paragraph. No "unfortunately". The reader's first second should
contain the thing they will be angry about.

## Incidents

- State confidence explicitly: `No reliable ETA; next checkpoint 15:20
  UTC.`
- Fixed intervals even with nothing new: `15:20 -- no change, still
  isolating.` (Google SRE gives this to a dedicated Comms Lead; GitLab's
  Communications Lead role fixes the update frequency per platform and
  posts on schedule even when nothing has changed -- see `sources.md`.)
- Impact in user terms, not component names.
- One channel, one owner, one update author. Side threads get summarized
  back.
- Say when it is over, and say when the write-up will exist.

## Apology and postmortem

What happened, who was affected, cause, fix, prevention. One line of
ownership, no groveling. Groveling spends the reader's attention on your
feelings instead of the failure.

Never blame a person in the summary; name the mechanism. "The deploy had no
canary step" beats "Ben deployed on a Friday." Per PagerDuty's postmortem
guidance: an individual's action is never a root cause -- the analysis goes
deeper than human action. Per Atlassian's: be exact, not "a traffic spike" --
say precisely how much and which metric changed.

## Saying no

Make the trade-off visible, offer three options, recommend one:

> `Adding the export to this sprint means dropping the import. Options:
> ship export and slip import a week; ship both roughly and harden later;
> ship neither and take the migration first. I recommend the first -- the
> export is what the customer actually asked for.`

Never a bare "no", never a bare "yes" that quietly eats the buffer.

## Stakeholder updates

Outcome, then risk, then decision needed, then what changed. Detail in an
appendix or a link. Executives want the decision; they do not want the
mechanism.

## Anti-patterns

- Chronology instead of priority
- "Still working on it" with no delta
- Urgency without impact
- ETA invented to end the conversation
- Escalating without an ask
- Softening bad news into invisibility

## Checklist

- Sentence one is the point
- Impact stated in someone else's terms
- Every ask has an owner and a time
- Confidence stated, not implied
- One line of ownership if it is yours
