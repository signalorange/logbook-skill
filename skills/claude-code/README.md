# LOGBOOK skill for Claude Code

A Claude Code skill that helps developers adopt and maintain **LOGBOOK**, an open markdown convention for organizing project context, specs, decisions, and learnings so any AI coding agent can read and maintain them. This is the reference implementation for the `signalorange/logbook` repository.

- **Spec compatibility:** implements LOGBOOK spec **v0.4**.
- **Skill version:** 0.4.0
- **License:** MIT (see the repo [`LICENSE`](../../LICENSE))
- **Repo:** [`signalorange/logbook`](../../README.md)

## Install

User-global (available across every project on your machine):

```bash
mkdir -p ~/.claude/skills/
git clone https://github.com/signalorange/logbook.git /tmp/logbook
cp -R /tmp/logbook/skills/claude-code ~/.claude/skills/logbook
```

Repo-local (lives in one project's `.claude/skills/`):

```bash
mkdir -p .claude/skills/
git clone https://github.com/signalorange/logbook.git /tmp/logbook
cp -R /tmp/logbook/skills/claude-code .claude/skills/logbook
```

Either way, Claude Code discovers it via the `name` and `description` in `SKILL.md`.

## Quick start

In a fresh Claude Code session, any of these prompts will trigger the skill:

```
> set up logbook here
> I have an idea: rate-limit the public API by IP
> mark feat-rate-limit-public-api as shipped
```

From there the skill walks you through scaffolding, capturing ideas, promoting ideas to feature specs, recording decisions during work, and shipping/archiving features as they complete.

## What this skill does

When activated by Claude Code, the skill enables eleven workflows:

1. **bootstrap** · scaffold LOGBOOK in a greenfield repo
2. **migrate** · consolidate scattered TODO/AGENTS/CLAUDE/specs into LOGBOOK (discovery, plan, execution, cleanup phases, each gated by user approval)
3. **daily-use** · read on session start, append decisions, propose notes additions
4. **capture-idea** · append to `ideas.md` (only on explicit request)
5. **promote-idea** · turn an idea into a feature spec
6. **ship-feature** · flip status to shipped, extract learnings to notes
7. **archive-feature** · move shipped/abandoned features to `archive/`
8. **regenerate-index** · rebuild `LOGBOOK/features/INDEX.md` from frontmatter
9. **search-logbook** · find features by status, branch, recency, or keyword
10. **surface-candidate** · agent auto-surfaces a candidate to `candidates.md` when a v0.3 trigger fires (`deferred`, `alternative`, `out-of-scope`, `out-of-band`); silent write, REQUIRED in every conforming LOGBOOK
11. **triage-candidates** · human reviews `candidates.md` and promotes to `ideas.md` or drops

## Layout

```
skills/claude-code/
  SKILL.md                 main entry, triggering description, decision tree
  README.md                this file
  templates/               copy-paste templates for every LOGBOOK file
  workflows/               step-numbered procedures, one per scenario
  scripts/                 index generators in Elixir, Python 3, and bash
  examples/                realistic active and shipped features for reference
```

## Universal conventions

These apply to every LOGBOOK project, regardless of stack:

- Markdown only.
- **No em-dashes.** Use commas, parentheses, or middle dots (`·`).
- Dates are `YYYY-MM-DD`. Always absolute.
- Slugs are lowercase, dash-separated.
- Feature frontmatter has two REQUIRED fields (`status`, `branch`) plus one OPTIONAL recognized field (`parent: feat-<slug>`). `parent` is REQUIRED on revivals, follow-ups, and iterations (spec v0.4 §4.3, §6.4).
- `ideas.md` and feature `## Decisions` logs are append-only.

Project-specific conventions live in the project's own `LOGBOOK.md`. When project rules conflict with this skill, the project wins.

## Multi-harness

LOGBOOK is harness-agnostic. Aliases (`CLAUDE.md`, `AGENTS.md`, `.cursorrules`, etc.) all redirect to `LOGBOOK.md`. The convention works the same way for Claude Code, Cursor, Aider, Goose, and any future tool. See the parent repo's [`README.md`](../../README.md) for non-Claude implementations as they ship.

## Contributing

Issues and PRs welcome. See [`CONTRIBUTING.md`](../../CONTRIBUTING.md) at the repo root.

## License

MIT. See [`LICENSE`](../../LICENSE).
