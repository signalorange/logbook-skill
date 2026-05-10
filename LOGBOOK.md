# LOGBOOK (this repo)

This repository is the home of the LOGBOOK convention itself: the spec, the harness implementations (skills, plugins), examples, and shared tooling. As such, this `LOGBOOK.md` describes the conventions we apply to maintaining the convention, not a downstream user project.

## Stack

- Markdown for everything user-facing (spec, docs, READMEs).
- Bash, Python 3, and Elixir for shared tooling scripts (no required runtimes; pick the one that matches your environment).
- Per-harness implementations may use whatever language the harness expects (e.g. JSON or YAML metadata for Claude Code skills).

## Conventions

- No em-dashes. Use commas, parentheses, or middle dots (`·`). The CI gate enforces this.
- Dates are `YYYY-MM-DD`. Always absolute.
- File and directory names are lowercase, dash-separated.
- Branch naming: `feat-<slug>` for features, `fix-<slug>` for fixes, `chore-<slug>` for plumbing.
- Spec changes require a version bump in the spec itself and a CHANGELOG entry.
- Skills must declare their `spec_version` in frontmatter so users can verify compatibility.

## Non-goals

- This repo does not host downstream projects' LOGBOOKs. It only hosts the convention.
- We do not provide official integrations for every AI tool; we welcome community contributions for new harnesses.
- The convention does not replace changelogs, ADRs, or API docs. Those have their own purposes.

## Reading order for agents

1. This file.
2. `LOGBOOK/notes.md` for repo-specific patterns and gotchas.
3. The active feature file matching the current branch, if any.
4. `LOGBOOK/features/INDEX.md` for the broader picture.

Do not read `LOGBOOK/ideas.md` unless explicitly asked.

## Status

- LOGBOOK adopted: 2026-05-10
- Index regenerated: manual (run `scripts/logbook_index.py` from the repo root)
- Active feature count: see `LOGBOOK/features/INDEX.md`
