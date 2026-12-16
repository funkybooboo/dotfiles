# Haskell

Already the far end of this spectrum; the work is turning the warnings on.

```haskell
newtype UserId = UserId Int              -- rule 3, erased at runtime
data Payment = Card String | Cash        -- rule 1, exhaustive under -Wincomplete-patterns
```

`-Wall -Werror -Wincomplete-uni-patterns -XStrictData` in the cabal file.
Rule 12: `Maybe`/`Either`, never a sentinel. Rule 7: `Data.Map.Strict`,
strict fields, `-XStrict`.
