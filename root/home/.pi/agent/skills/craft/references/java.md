# Java

Modern Java (21+) finally has the machinery; the culture is still catching up.

```java
// Rules 1, 15 -- sealed + records give real exhaustiveness
sealed interface Payment permits Card, Cash, Transfer {}
record Card(String last4) implements Payment {}
record Cash() implements Payment {}
record Transfer(IBAN to) implements Payment {}

String describe(Payment p) {
    return switch (p) {                 // no default: adding a variant breaks this
        case Card c     -> "card " + c.last4();
        case Cash c     -> "cash";
        case Transfer t -> "to " + t.to();
    };
}

// Rule 12 -- Optional is a return type, never a field or parameter
Optional<User> find(long id);

// Rule 7 -- records are shallowly immutable; prefer List.copyOf over storing a mutable list
record Order(List<Item> items) {
    Order { items = List.copyOf(items); }
}
```

Rule 22: `public` is *not* the default in Java -- package-private is. Stop
prefixing everything. Rule 11: checked exceptions were the right instinct
implemented badly; if you must use them, never `catch (Exception e) {}`.
Rule 7 substitute: `final` on every local and field, and turn on Error Prone /
NullAway in CI.
