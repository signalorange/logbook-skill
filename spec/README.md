# LOGBOOK spec

This directory contains the normative specification for the LOGBOOK convention. Implementations (Claude Code skills, Cursor rules, plugins for other AI coding tools, etc.) declare which spec version they target so that users can verify compatibility.

## Current version

**v0.3** (2026-05-10): makes `LOGBOOK/candidates.md` REQUIRED and auto-surfaced (breaking change vs v0.2).

The current spec lives at [`v0.3/spec.md`](v0.3/spec.md). Prior versions remain in their own directories under `spec/`.

## How to cite

When referring to a specific requirement in writing or in code comments, cite the section number and the spec version, for example:

```
LOGBOOK v0.1 §4.2 (frontmatter required fields)
```

When implementations declare conformance, they MUST use the version string format `<MAJOR>.<MINOR>` (e.g. `0.1`, `1.0`). Pre-1.0 versions may introduce backwards-incompatible changes between minor releases; from v1.0 onward, breaking changes increment MAJOR.

## Versioning policy

- **Patch-level corrections** (typos, clarifications that do not change behavior) are folded into the current version in place. The change is recorded in this README under that version's bullet.
- **Backwards-compatible additions** (new optional fields, new optional sections) bump MINOR within a MAJOR series.
- **Backwards-incompatible changes** (renaming required fields, removing required sections, changing the meaning of a status) bump MAJOR.

The current MAJOR is `0`, indicating the spec is still pre-stable. Implementations should pin to a specific MINOR.

## Version history

- **v0.3** (2026-05-10): **BREAKING.** `LOGBOOK/candidates.md` becomes REQUIRED in every conforming LOGBOOK (was OPTIONAL in v0.2). Implementations MUST surface candidates automatically when one of four defined triggers fires (`deferred`, `alternative`, `out-of-scope`, `out-of-band`). Per-entry user confirmation removed in favor of a per-session batch summary. §12 retitled "Candidate ideas (required, auto-surfaced)" and substantially rewritten. §13.8 rewritten. §3.1 adds `candidates.md` to required files. v0.2 implementations are NOT conforming with v0.3 without an upgrade. Pre-1.0 minor versions may break compatibility per the policy below.
- **v0.2** (2026-05-10): adds §12 "Candidate ideas (optional, opt-in)" defining `LOGBOOK/candidates.md` for agent-surfaced thoughts and human triage. Renumbers former §12 (Implementation requirements) to §13 and former §13 (Versioning) to §14. Adds §13.8 (candidate handling implementation requirements). Backwards compatible: v0.1 implementations remain conforming because the new file is OPTIONAL and opt-in. Superseded by v0.3.
- **v0.1** (2026-05-10): initial release. Defines file layout, frontmatter shape, filename grammar, status lifecycle, append-only constraints, aliases, date format, and markdown conventions.

## Discussion and changes

Spec discussions, proposals, and amendments happen through GitHub issues and pull requests in the parent repository. Substantive changes to a published spec version (anything beyond typo fixes) require a version bump and a new `vX.Y/` directory; the prior version's directory remains frozen.

See [`../CONTRIBUTING.md`](../CONTRIBUTING.md) for contribution guidelines.

## License

The spec is offered under the MIT License (see [`../LICENSE`](../LICENSE)). You may implement, fork, vendor, or adapt it without restriction; attribution is appreciated but not required.
