# Style and naming

Mechanical rules that apply to every line (absorbed from the
coding-conventions skill, extracted from the knowledge base 2026-12-02):

- Variables: snake_case (`user_id`, `is_logged_in`); functions: camelCase,
  always a verb (`fetchUserData()`); types/classes: PascalCase nouns
  (`UserProfile`); constants: ALL_CAPS_WITH_UNDERSCORES (`MAX_RETRIES`)
- Booleans: question-based (`is_valid`, `has_items`, `can_retry`); ints:
  contextual suffixes (`_id`, `_count`, `_size`); floats: unit or meaning
  suffixes (`_ms`, `_percent`, `_amount`)
- Lists: plural nouns (`users`, `log_entries`); maps: `user_by_id`
- File and folder names: snake_case or dash-case; test names:
  `functionName_whenCondition_expectedResult`
- Indentation: 4 spaces, no tabs; semicolons where the language has them;
  explicit types where the language allows
- Max 3 levels of nesting -- refactor anything deeper; one concept per
  function, one concept per class (SRP)
- DRY: extract common behavior. KISS: simpler is better. YAGNI: never build
  ahead of need

(Immutability is rule 7's territory: `const`/`final` by default, mutation
the deliberate act.)
