# SQL

The schema *is* the parser. Every constraint you skip becomes an application
bug.

```sql
-- Rules 1, 2, 12
CREATE TABLE users (
  id         BIGINT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
  email      TEXT NOT NULL UNIQUE CHECK (email ~ '^[^@]+@[^@]+$'),
  verified   BOOLEAN NOT NULL DEFAULT false,
  verified_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  -- the two-field invariant, enforced by the database
  CONSTRAINT verified_iff_ts CHECK (
    (verified AND verified_at IS NOT NULL) OR
    (NOT verified AND verified_at IS NULL)
  )
);
```

Rule 15 substitute: `ENUM` types or a lookup table with a foreign key --
never a `VARCHAR` with a comment listing the valid values. Rule 8:
transactions with explicit `BEGIN`/`COMMIT` around any multi-statement unit.
