<!--
Template: LOGBOOK.md (project root)

Usage:
  Replace bracketed <placeholders> with project specifics.
  Keep section order and section names. Add new sections if the project
  needs them, but do not remove the listed ones.

  This file is the entry point for every AI agent. Keep it short.
  Detailed work belongs in LOGBOOK/notes.md and LOGBOOK/features/.
-->

# <Project name>

<one-line description of what this project does>

## Stack

- <language and framework, e.g. "TypeScript / Next.js 14">
- <database, e.g. "PostgreSQL via Prisma">
- <hosting, e.g. "Vercel">
- <other significant dependencies>

## Conventions

- **No em-dashes.** Use commas, parentheses, or middle dots (`·`).
- **Dates: `YYYY-MM-DD`.** Always absolute.
- **File naming:** lowercase, dash-separated.
- **Branch naming:** `feat-<slug>` for features, `fix-<slug>` for fixes.
- **Candidate channel:** off by default (spec v0.2 §12). To opt in, either create `LOGBOOK/candidates.md` with a `# Candidates` heading, or replace this bullet with "Candidate channel: enabled" to indicate agents may surface candidates here.
- <project-specific rule, e.g. "All API routes return `{ data, error }` shape.">
- <project-specific rule>

## Non-goals

- <thing this project explicitly does not do, e.g. "We do not optimize for SSR.">
- <thing>

## Reading order for agents

1. This file (`LOGBOOK.md`).
2. `LOGBOOK/notes.md` for codebase patterns, gotchas, anti-patterns.
3. The active feature file matching the current branch (`LOGBOOK/features/feat-<slug>.md`) if any.
4. `LOGBOOK/features/INDEX.md` for the broader picture.

Do not read `LOGBOOK/ideas.md` unless the user explicitly asks; it is the human-owned inbox.

## Writing guidance for agents

- Append to the current feature's `## Decisions` log when making non-trivial choices. Use today's date.
- Propose additions to `notes.md` when you discover a transferable pattern, gotcha, or anti-pattern. Show a diff and wait for confirmation.
- Never edit `LOGBOOK.md` (this file) without showing the proposed change first.
- Never modify `ideas.md` without an explicit user request.
- Use `git mv` for renames and archive moves.

## Status

- LOGBOOK adopted: <YYYY-MM-DD>
- Index regenerated: <YYYY-MM-DD or "manual">
- Active feature count: see `LOGBOOK/features/INDEX.md`
