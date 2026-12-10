# Swift

Value semantics by default; the idioms are close to Kotlin's.

```swift
enum Payment { case card(last4: String), cash }   // rules 1, 15
func describe(_ p: Payment) -> String {
    switch p {
    case .card(let l): return "card \(l)"
    case .cash:        return "cash"
    }                                              // exhaustive, compiler-checked
}

guard let id = params["id"] else { return .badRequest }   // rule 12
defer { cleanup() }                                       // rule 8
```

Rule 7: `let` and `struct` unless you have a reason for `class`. Rule 11:
`throws` + `try` is a typed-ish error path -- catch narrowly, never `try?`
to swallow silently.
