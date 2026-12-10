# Go

Go deliberately rejects most of this. Know exactly where it fails and what to
bolt on.

```go
// Rule 8 -- defer is Go's one genuine RAII win. Use it every single time.
f, err := os.Open(p)
if err != nil { return err }
defer f.Close()

// Rules 1, 4 -- no sum types. The idiom is an unexported marker method.
type Shape interface{ isShape() }
type Circle struct{ R float64 }
func (Circle) isShape() {}
type Square struct{ S float64 }
func (Square) isShape() {}

switch s := s.(type) {
case Circle: // ...
case Square: // ...
default: panic("new shape: update me")   // no compiler help, ever
}

// Rule 3 -- named types are the only newtype you get
type UserID int64
type OrderID int64
```

Rule 6: run `go test -race` in CI, no exceptions. Rule 12: `(T, bool)` and
`(T, error)` returns, never a nil sentinel. Rule 13: `errors.Is`/`errors.As`,
and wrap with `%w` so the chain survives. Rule 1 substitute: since you can't
make illegal states unrepresentable, write a `Validate()` method and call it
in the constructor -- then keep the struct fields unexported so nobody
bypasses it.
