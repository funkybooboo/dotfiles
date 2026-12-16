# Design rules (33-35)

Read when a product, feature, or scope decision comes up. Rule numbers are
continuous across the reference files: rules 1-27 live in rules.md, 28-32
in fixing.md. Source: adapted from pstack's experience-first principle
(Lauren Tan, MIT) and the operator's USE/HOST/BUILD role doctrine.

33. **The user is whoever consumes the work.** The end user, the operator
    who runs it, the colleague who imports it, the engineer who maintains
    it next. Justify every feature and every change from what that person
    observes; name them when scoping, and explain impact from their
    perspective. A change with no observable effect on any of them needs
    a second look.

34. **Ship less, ship better.** When implementation convenience conflicts
    with the user's experience, the experience wins. A polished core loop
    beats ten rough features; every feature must serve the central
    workflow or get out of the way. Details are the product:
    transitions, feedback, error states.

35. **Prototype before committing.** A contested design decision is
    cheaper in throwaway form -- a scratch script, a fake, a tiny page --
    than in production code. Build the small version, compare it against
    the user's actual path, then commit to the shape that survives.
