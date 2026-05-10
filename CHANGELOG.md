# Changelog

All notable changes to the LOGBOOK convention and its reference implementations are documented here. The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Added

- Initial LOGBOOK convention spec v0.1 at [`spec/v0.1/spec.md`](spec/v0.1/spec.md), with versioning policy and citation guidance at [`spec/README.md`](spec/README.md).
- LOGBOOK convention spec v0.2 at [`spec/v0.2/spec.md`](spec/v0.2/spec.md): adds §12 "Candidate ideas (optional, opt-in)" defining `LOGBOOK/candidates.md` for agent-surfaced thoughts and human triage; renumbers former §12 (Implementation requirements) to §13 and former §13 (Versioning) to §14; adds §13.8 (candidate handling). Backwards-compatible with v0.1.
- Initial Claude Code skill at [`skills/claude-code/`](skills/claude-code/).
- Skill version 0.2.0 implementing spec v0.2 (originally shipped at 0.1.0 / v0.1; bumped in the same Unreleased window). Adds workflows for `surface-candidate` and `triage-candidates`.
- Templates for the LOGBOOK root, ideas, notes, feature files, INDEX, and CLAUDE/AGENTS aliases.
- Workflows for bootstrap, migration, daily use, capture-idea, promote-idea, ship-feature, archive-feature, regenerate-index, search-logbook, surface-candidate, and triage-candidates.
- Index generation scripts in Elixir, Python 3, and bash (identical behavior).
- Examples: a populated `LOGBOOK.md` root, an active feature, a shipped feature, and a populated `notes.md`.

