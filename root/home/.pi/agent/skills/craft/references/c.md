# C

No safety net at all; the conventions are load-bearing.

```c
/* Rule 22 -- opaque type: the definition lives only in the .c */
typedef struct db db;
db  *db_open(const char *path);   /* rule 8: creation/destruction are a pair */
void db_close(db *d);

/* Rules 1, 4 -- a tagged union instead of four independent bools */
enum conn_state { CONN_IDLE, CONN_OPEN, CONN_CLOSED };
struct conn { enum conn_state st; union { int fd; } u; };

/* Rules 7, 10 -- const on every input, restrict to promise no aliasing */
size_t hash(const char *restrict s, size_t n);
```

Rule 24: `-Wall -Wextra -Werror -Wconversion -fanalyzer`, plus ASan/UBSan in
CI. Rule 11: return an `enum` status and take an out-param -- never encode
failure in a magic `-1`. Rule 12: `bool` + out-param beats a NULL that might
mean three things. Rule 8 substitute: every `_create` has a `_destroy` in the
same header, and a single `goto cleanup` ladder per function. Rule 5: a
comment above a struct listing valid field combinations is a union you
haven't written yet.
