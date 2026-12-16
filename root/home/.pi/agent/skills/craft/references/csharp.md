# C#

Same shape as Java but with better defaults available.

```csharp
public abstract record Payment;              // rules 1, 15
public sealed record Card(string Last4) : Payment;
public sealed record Cash : Payment;

public static string Describe(Payment p) => p switch {
    Card c => $"card {c.Last4}",
    Cash   => "cash",
    _      => throw new UnreachableException(),
};

#nullable enable                              // rule 12 -- turn nullability on
public sealed record User { public required string Email { get; init; } }  // rules 2, 7

using var conn = Open();                     // rule 8
```

Rule 22: `internal` is the default you should be reaching for, not `public`.
Rule 24: `TreatWarningsAsErrors` plus the built-in analyzers and
`Microsoft.CodeAnalysis.NetAnalyzers` at `latest-recommended`.
