# LOGBOOK

LOGBOOK is an open markdown convention for organizing project context, specs, decisions, and learnings so that any AI coding agent (Claude Code, Cursor, Aider, Goose, and others) can read and maintain them. It replaces the messy mix of `TODO.md`, `AGENTS.md`, `CLAUDE.md`, scattered `specs/`, and ad-hoc notes that accumulate in mature codebases.

## Structure

```
LOGBOOK.md              project conventions, reading order, stack, non-goals
LOGBOOK/
  ideas.md              human-owned inbox, append-only, dated entries
  notes.md              codebase learnings, patterns, anti-patterns
  features/
    INDEX.md            optional auto-generated dashboard
    feat-<slug>.md      one feature per file, frontmatter: status + branch
    archive/            shipped >90 days or abandoned
CLAUDE.md, AGENTS.md    one-line aliases pointing to LOGBOOK.md
```

## Roles

- Humans own intent (`ideas.md`).
- Agents own execution logs (per-feature `## Decisions`).
- Both contribute to learnings (`notes.md`).
- Status frontmatter (`draft | active | shipped | abandoned`) drives lifecycle.

## Repo layout

```
spec/                   the LOGBOOK convention spec (authoritative reference)
skills/                 harness-specific implementations
examples/               sample LOGBOOK trees from real and fictional projects
scripts/                shared tooling, including index generators
docs/                   long-form articles, design notes, FAQ
```

## Spec

The current spec version is `0.1`. See [`spec/`](spec/) for the canonical document. Any LOGBOOK implementation must declare which spec version it targets.

## Implementations

### Claude Code

The reference implementation lives at [`skills/claude-code/`](skills/claude-code/). It supports bootstrap, migration, daily use, capture/promote/ship/archive flows, and index regeneration. See its [README](skills/claude-code/README.md) for installation and usage.

| Implementation | Path | Spec | Skill version |
|---|---|---|---|
| Claude Code | [`skills/claude-code/`](skills/claude-code/) | 0.1 | 0.1.0 |

Contributions for other harnesses (Cursor, Aider, Goose, etc.) are welcome; see [`CONTRIBUTING.md`](CONTRIBUTING.md).

## Universal conventions

- Markdown only.
- No em-dashes. Use commas, parentheses, or middle dots (`·`).
- Dates are `YYYY-MM-DD`. Always absolute.
- Slugs are lowercase, dash-separated.
- Feature frontmatter has exactly two fields: `status` and `branch`.
- `ideas.md` and feature `## Decisions` logs are append-only.

## Contributing

See [`CONTRIBUTING.md`](CONTRIBUTING.md). Issues and pull requests welcome.

## License

MIT. See [`LICENSE`](LICENSE).
