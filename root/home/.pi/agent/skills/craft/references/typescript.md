# TypeScript

Types are erased, so every guarantee needs a runtime parse at the boundary.
The compiler is a linter, not a proof.

```ts
// Rule 3 -- branded types survive the erasure
type UserId  = string & { readonly __brand: "UserId" };
type OrderId = string & { readonly __brand: "OrderId" };

// Rules 1, 15 -- discriminated union, and `never` closes the switch
type Payment = { kind: "card"; last4: string } | { kind: "cash" };
function describe(p: Payment): string {
  switch (p.kind) {
    case "card": return `card ${p.last4}`;
    case "cash": return "cash";
    default: { const _exhaustive: never = p; return _exhaustive; }
  }
}

// Rule 2 -- parse at the edge with a schema, never trust a cast
const User = z.object({ id: z.string().brand<"UserId">(), email: z.string().email() });
type User = z.infer<typeof User>;
const u = User.parse(await res.json());   // the only place data becomes a type

// Rule 7 -- readonly everywhere
function apply(cfg: Readonly<Config>) {}
```

`strict`, `noUncheckedIndexedAccess`, `exactOptionalPropertyTypes`, and
`noImplicitAny` are non-negotiable. Rule 14: ban implicit `any`; `unknown` at
every boundary and narrow explicitly. Rule 12: return `T | null` and make
the caller handle it -- or a `Result` union
`{ ok: true; v: T } | { ok: false; e: E }`.
