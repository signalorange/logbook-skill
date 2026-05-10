# Contributing

Thanks for your interest in LOGBOOK. The convention thrives on real-world feedback; spec ambiguities, missing workflows, and harness-specific edge cases are all welcome topics.

## Before you start

- Read [`README.md`](README.md) for the high-level convention.
- Read [`LOGBOOK.md`](LOGBOOK.md) for repo-specific conventions.
- Skim [`spec/`](spec/) so any proposed change can be cited against the current spec version.

## What kind of contribution fits

- **Spec clarifications and additions:** open an issue first to discuss; PRs that change normative wording should bump the spec version.
- **New harness implementations:** add a directory under `skills/` (or `plugins/`, `integrations/`, depending on the harness). Include a `README.md` and declare `spec_version` somewhere discoverable.
- **Bug fixes in shared scripts:** PRs welcome. Add a test or a sample input that demonstrates the fix.
- **Documentation, examples, FAQ:** PRs welcome.

## Conventions that apply to every PR

- No em-dashes. Use commas, parentheses, or middle dots (`·`). CI enforces this.
- Dates are `YYYY-MM-DD`. Always absolute.
- File and directory names are lowercase, dash-separated.
- Markdown lint passes (consistent heading hierarchy, fenced code blocks, no trailing whitespace).

## Commit messages

Conventional commits format:

```
<type>(<scope>): <subject>

<body>
```

Common types: `feat`, `fix`, `docs`, `chore`, `refactor`, `test`. Scope is optional but encouraged (`spec`, `skills`, `scripts`, `docs`, etc.).

## License

By contributing, you agree that your contributions are licensed under the MIT License (see [`LICENSE`](LICENSE)).
