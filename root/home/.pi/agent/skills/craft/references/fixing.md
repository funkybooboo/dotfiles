# Fixing, verifying, and building (rules 28-32)

Read when debugging, fixing a defect, verifying work, or doing repeated
non-trivial work. Rule numbers are continuous across the reference files:
rules 1-27 live in rules.md; these are 28-32; design is 33-35.

28. **Quick fixes are considered harmful.** A patch at the symptom hides the class. Trace each defect to the first place the system went wrong and fix it there; ask why until the answer is a wrong decision in the code. A guard, retry, swallowed error, or clamped value is a fix only when the state it handles is legitimate -- otherwise it hides the bug. Then fix the pattern, not the instance: every place with the same fault.

29. **Prove it works.** Verify against the real artifact: run the feature, read the actual value, inspect the diff. "It compiles," self-reports, file mtimes, and cached output do not count. When a check fails, suspect the observation method before the system. Script the check when you can -- a deterministic script that reruns the comparison beats a one-time look.

30. **Build the lever.** For non-trivial repeated work (a sweep, migration, bulk edit, recurring check), build the committed, rerunnable tool that does or proves it -- codemod, script, generator -- instead of doing it by hand. The bar is triviality, not repetition: skip the tool only for a couple of obvious edits. Do the first unit by hand, build the tool, prove it by rerunning on that unit, commit it. The tool is the artifact a reviewer reruns.

31. **Sequence verifiable units.** Break multi-step work into small units that each end in a check, and do not advance until the current one is green. Deliver in the order that proves the work: the failing test first, then the fix; the deletion before the reshape; the baseline before the treatment.

32. **Comments are why-only.** Narration, justification, and notes-to-future-agents are the same defect class as unsolicited markdown files: they go stale and enforce nothing. Delete them; let the code carry what they said (rule 5). A comment survives only when it states a non-obvious why -- a `// SAFETY:` invariant, a workaround with its reason and expiry. If the fix is structural, use only the structural fix; the comment is the symptom.
