# Changelog

All notable changes to the LOGBOOK convention and its reference implementations are documented here. The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Added

- Initial LOGBOOK convention spec v0.1 at [`spec/v0.1/spec.md`](spec/v0.1/spec.md), with versioning policy and citation guidance at [`spec/README.md`](spec/README.md).
- LOGBOOK convention spec v0.2 at [`spec/v0.2/spec.md`](spec/v0.2/spec.md): adds §12 "Candidate ideas (optional, opt-in)" defining `LOGBOOK/candidates.md` for agent-surfaced thoughts and human triage; renumbers former §12 (Implementation requirements) to §13 and former §13 (Versioning) to §14; adds §13.8 (candidate handling). Backwards-compatible with v0.1. **Superseded by v0.3.**
- LOGBOOK convention spec v0.3 at [`spec/v0.3/spec.md`](spec/v0.3/spec.md): **BREAKING change vs v0.2.** Makes `LOGBOOK/candidates.md` REQUIRED in every conforming LOGBOOK (§3.1). Implementations MUST auto-surface candidates on four defined triggers (`deferred`, `alternative`, `out-of-scope`, `out-of-band`) per §12.4. Per-entry user confirmation removed in favor of REQUIRED per-session batch summary (§12.8). §13.8 rewritten. Pre-1.0 minor break per versioning policy. **Superseded by v0.4.**
- LOGBOOK convention spec v0.4 at [`spec/v0.4/spec.md`](spec/v0.4/spec.md): adds the OPTIONAL `parent: feat-<slug>` frontmatter field (§4.3) for feature lineage. Defines three lineage relationships (revival, follow-up, iteration) in §6.4 and REQUIRES `parent` whenever a lineage relationship exists. Adds §11.2 requiring generated `INDEX.md` to include a Lineage section when any feature has a `parent`. Adds §13.9 implementation requirements. Additive vs v0.3.
- Initial Claude Code skill at [`skills/claude-code/`](skills/claude-code/).
- Skill version 0.4.0 implementing spec v0.4 (originally shipped at 0.1.0 / v0.1; bumped three times in the same Unreleased window). Adds lineage rendering to all three index scripts (Python, bash, Elixir) per spec v0.4 §11.2: scans `LOGBOOK/features/archive/` so archived parents resolve, builds a children-by-parent tree, renders a `## Lineage` section when any feature has a `parent`. `promote-idea.md` now prompts for `parent` on revival/follow-up. `archive-feature.md` preserves the `parent` field on move and notes that child slugs still resolve via the slug, not the file path. Templates and skill `README.md` updated to describe the OPTIONAL `parent` field. Skill version 0.3.0 (prior) implemented spec v0.3 candidate auto-surfacing.
- Templates for the LOGBOOK root, ideas, notes, feature files, INDEX, and CLAUDE/AGENTS aliases.
- Workflows for bootstrap, migration, daily use, capture-idea, promote-idea, ship-feature, archive-feature, regenerate-index, search-logbook, surface-candidate, and triage-candidates.
- Index generation scripts in Elixir, Python 3, and bash (identical behavior).
- Examples: a populated `LOGBOOK.md` root, an active feature, a shipped feature, and a populated `notes.md`.

