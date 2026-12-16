---
name: ssh-fleet
description: >
  Diagnoses fleet-wide SSH publickey failures that appear suddenly with
  clean host-side evidence. The usual cause is client-side: the
  ssh-agent lost the passphrase key on a session restart. One command
  checks it; host forensics come last. Triggers: Permission denied
  (publickey) on many hosts at once, ssh-add agent has no identities,
  BatchMode ssh failing fleet-wide, homelab ssh suddenly denied,
  publickey-hostbound-v00, PerSourcePenalties deferrals.
---

# SSH fleet failures

Fleet-wide `Permission denied (publickey)` appearing suddenly, with clean
host-side evidence: check the CLIENT first, before any host forensics.

## The one-command check

```
ssh-add -l
```

"agent has no identities" means the agent lost the key; a session restart
can do it. The key has a passphrase and works only because the ssh-agent
holds it unlocked. Fix: the operator runs `ssh-add ~/.ssh/id_ed25519` once.

## Red herrings -- ignore these

- "Server accepts key" in verbose output
- "publickey-hostbound-v00"
- PerSourcePenalties deferrals

Never start host forensics before the client check above. Source: the
2026-11-25 incident, where host-side evidence was clean and the client
agent had simply lost the key.
