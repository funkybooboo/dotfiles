# Python

The type system is optional and therefore a discipline, not a guarantee.
`mypy --strict` / pyright in CI is the whole game.

```python
from contextlib import contextmanager
from dataclasses import dataclass
from typing import NewType, assert_never

UserId = NewType("UserId", int)          # rule 3

@dataclass(frozen=True)                  # rules 7, 1
class Card: last4: str
@dataclass(frozen=True)
class Cash: pass
Payment = Card | Cash

def describe(p: Payment) -> str:
    match p:                             # 3.10+; exhaustive under a checker
        case Card(last4=l): return f"card {l}"
        case Cash(): return "cash"
        case _: assert_never(p)          # rule 15

# Rule 8
@contextmanager
def open_db(path):
    d = connect(path)
    try: yield d
    finally: d.close()

# Rule 7/11 -- never a mutable default
def run(items: list[int] | None = None): ...
```

Rule 2: Pydantic/Zod-style models at the HTTP boundary; nothing downstream
re-checks. Rule 13: `raise ... from e`, and `except Exception: pass` is a
bug. Rule 12: `Optional[X]` is a return type; a function that returns `None`
on success *and* on failure is two functions.
