<!--
LOGBOOK/notes.md (this repo)

Patterns, anti-patterns, gotchas, and glossary entries for working on the
LOGBOOK convention repo (spec, skills, scripts, docs).

Rules:
  · Agents may propose additions; user confirms before merging.
  · Each entry should be transferable for the next contributor.
  · No em-dashes.
-->

# Notes

## Patterns

<!-- Conventions and approaches that have proven useful in this repo. -->

- **Spec version bumps copy the prior directory.** Bumping spec/vX.Y to spec/vX.Y+1 is done by `cp -R` of the prior directory and editing the copy in place. The prior directory remains frozen forever (linkable, citable, no future edits). Cited from `feat-agent-proposed-ideas` (v0.1 → v0.2), `feat-mandatory-auto-candidates` (v0.2 → v0.3), and `feat-parent-frontmatter` (v0.3 → v0.4).
- **REQUIRED-when-relationship-exists captures conditional spec rules cleanly.** When a field is OPTIONAL most of the time but MUST be set under specific conditions, encode both: declare the field OPTIONAL in the frontmatter section, then in a separate semantic section (here, §6.4 lineage) define the conditions that make it REQUIRED. This keeps the frontmatter section flat and pushes intent rules where they belong. Cited from `feat-parent-frontmatter` (parent OPTIONAL on independent features, REQUIRED on revivals/follow-ups/iterations).
- **Lineage is rendered in a dedicated INDEX section, not as a per-row column.** Mixing lineage into the per-status tables clutters the common case (most features have no parent) and forces readers to scan two places. A dedicated `## Lineage` section at the bottom presents trees as nested lists, omitted entirely when no feature has a parent. Cited from `feat-parent-frontmatter` (v0.4 §11.2).
- **Index scripts scan archive/ for lineage but exclude it from per-status tables.** Per §11.1, per-status tables only include `features/` files. Per §11.2, lineage rendering must also include archive/ rows so that archived parents and their living descendants surface in one tree. The two passes are kept separate in the script (collect_all → filter live for tables → use all for lineage). Cited from `feat-parent-frontmatter`.
- **Pre-1.0 MINOR breakage is the right tool for design corrections.** When a just-shipped feature reveals the design was wrong, ship a NEW feature with a new spec MINOR rather than building backwards-compat shims or amending the prior feature (which is forbidden by §6.2 since shipped is terminal). Pre-1.0 versioning explicitly allows MINOR-level breakage; use it. Cited from `feat-mandatory-auto-candidates` (v0.2 opt-in design replaced wholesale by v0.3 mandatory auto-surface, three commits later).
- **Optional spec features need opt-in plus graceful fallback.** When adding an OPTIONAL feature to the spec (e.g. `candidates.md` in v0.2 §12), define an explicit opt-in mechanism (file presence or `LOGBOOK.md` declaration) and require implementations to behave identically in the unopted state. This keeps prior versions conforming without modification. Cited from `feat-agent-proposed-ideas` (spec v0.2 §12.3).
- **Append-only with a controlled exception cross-references both ways.** When a file is append-only (§12.4) but a single workflow is allowed to remove entries (§12.6 triage), both sections must cite each other so a reader landing on one cannot miss the other. Cited from spec v0.2 §12.4 and §12.6.

## Anti-patterns

<!-- Things that have caused issues in spec or implementation work. Avoid these. -->

## Gotchas

<!-- Surprising behavior in tooling, harnesses, or our own conventions. -->

- **Renumbering spec sections via Edit replace_all is a footgun.** When a spec change inserts a new section (e.g. inserting §12 forces §12 → §13 and §13 → §14), the new section's subsections share numbers with the renumbered ones (`### 12.1` appears in both). Use unique title text in `old_string` (e.g. `### 12.1 Version declaration` not `### 12.1`) to disambiguate. Cited from the v0.1 → v0.2 spec bump.
- **Required entry-format fields are a breaking change for existing files.** When a spec adds a REQUIRED field to an entry format (e.g. v0.3 §12.5 adding `trigger:` to candidate bullets), all existing entries become non-conforming. Decide explicitly: tolerate-and-grandfather, rewrite-on-upgrade, or require explicit migration. v0.3 chose rewrite for the example file but did not specify how implementations handle stragglers. Cited from `feat-mandatory-auto-candidates`.

## Glossary

<!-- Project-specific terms an outside reader would not know. -->

- **Harness**: An AI coding tool that consumes LOGBOOK (Claude Code, Cursor, Aider, Goose, etc.).
- **Spec version**: The version of the LOGBOOK convention an implementation targets. Declared in implementation metadata so users can verify compatibility.
- **Candidate**: An agent-proposed thought awaiting human triage in `LOGBOOK/candidates.md`. Distinct from an idea (which is human-owned). See spec v0.2 §12.
- **Triage**: The human action of moving a candidate from `candidates.md` to `ideas.md` (promote) or removing it (drop). See spec v0.2 §12.6.
