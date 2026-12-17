# Security Policy

This repo is the operator's machine configuration -- not a service,
not a library. Nobody should be running software found here except
on the machine it declares.

## Reporting a Vulnerability

**Do not report security vulnerabilities through public GitHub issues.**

Report privately to the operator: **nate.stott@pm.me**.

You should receive a response within 48 hours.

## What to include

- What you found, and where (file paths)
- Step-by-step reproduction, if it applies to a deployed config
- Your assessment of impact

## What this repo owes you

Nothing beyond thanks: it is a personal configuration repo with no
users, no releases, and no support commitments. Fixes land when the
operator lands them.

## Standing rules the repo holds for itself

- Secrets never land in git: they live in the Proton Pass vault and
  are materialized by `secretmgr` ([secrets](docs/operator/secrets.md)).
  The pre-commit hook rejects token patterns, key files, and secret
  configs without their `.tmpl` form.
- The guards ([RULEBOOK.md](RULEBOOK.md)) run on every commit and
  every push, on a hash-locked runtime.
