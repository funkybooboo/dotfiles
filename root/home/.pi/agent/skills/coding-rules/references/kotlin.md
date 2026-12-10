# Kotlin

Nullability is in the type system, which puts it years ahead of Java.

```kotlin
sealed interface Payment                    // rules 1, 15
data class Card(val last4: String) : Payment
data object Cash : Payment

fun describe(p: Payment): String = when (p) {   // exhaustive on sealed, no else
    is Card -> "card ${p.last4}"
    Cash    -> "cash"
}

val port = raw.toInt().also { require(it in 1..65535) }   // rule 2
FileInputStream(f).use { it.readBytes() }                 // rule 8
```

Rule 7: `val` over `var`, `data class` fields over mutable beans. Rule 12:
don't paper over a nullable with `!!` -- it's Kotlin's `unwrap`.
