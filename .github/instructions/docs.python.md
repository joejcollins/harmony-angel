---
description: 'Python coding conventions following the Google Python Style Guide'
applyTo: '**/*.py'
---

# Python instructions

Follow the Google Python Style Guide. More specific package instructions and
configured formatter or linter settings take precedence where they differ.

## Style

- Use four spaces for indentation, never tabs and avoid trailing whitespace.
- Use two blank lines between top-level definitions and one between methods.
- Do not use semicolons to end lines or combine statements.
- Limit lines to 80 characters unless the package's formatter or linter
  configures a different limit. Prefer implicit line continuation; do not use
  backslashes to continue code lines.
- Use `snake_case` for modules, functions, and variables; `CapWords` for
  classes; and `UPPER_SNAKE_CASE` for constants. Prefix private names with `_`.
- Group imports in this order: `__future__`, standard library, third party,
  and local. Sort them with the configured tool. Import modules using their
  full package names; avoid relative and wildcard imports. Import individual
  symbols only from `typing`, `collections.abc`, or `typing_extensions` for
  type checking.

## Types and documentation

- Add type annotations to public APIs and when they clarify intent. Prefer
  built-in collection types and `X | None` when supported by the target
  Python version.
- Use triple-double-quoted docstrings. Start with a concise, punctuated
  summary; add a blank line before details. Document public classes and
  functions that are non-trivial or have non-obvious behaviour. Document
  public class attributes. Use Google-style `Args:`, `Returns:`, `Yields:`,
  and `Raises:` sections when they clarify the contract.
- Use syntax supported by the package's declared Python version.

## Correctness

- Use stable, immutable default values; avoid mutable or runtime-computed
  defaults.
- Prefer built-in exception types when appropriate. Catch specific exceptions,
  keep `try` blocks small, and avoid bare `except:` or catching `Exception`
  except when re-raising or at an intentional isolation boundary.
- Avoid mutable global state.
- Do not use `assert` for runtime validation; assertions are appropriate for
  tests and internal invariants.
- Keep functions focused and comprehensions simple; avoid multiple `for`
  clauses or filter expressions in a comprehension. Comment non-obvious
  intent, not what the code already says.

## Tests

- Follow the package's existing test framework and conventions.
- Add focused tests for changed behaviour and important edge cases. Use
  descriptive names that identify the behaviour and condition being tested.
- Structure tests with `# ARRANGE`, `# ACT`, and `# ASSERT` sections, in that
  order. Test application handlers directly, separately from HTTP routing tests.

See the [Google Python Style Guide](https://google.github.io/styleguide/pyguide.html)
for the complete guidance.
