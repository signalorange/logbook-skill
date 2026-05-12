---
status: shipped
branch: feat-parent-frontmatter
---

# Parent frontmatter for feature lineage

## Intent

Feature work iterates: a shipped feature gets a small follow-up, an abandoned attempt is revived under a new slug, or a deliberate v2 reworks the prior design. Today the spec handles this only in prose (§6.2: "To revive an abandoned feature, create a new feature file with a new slug and link to the prior file in `## Links`."), which leaves descendants discoverable only by reading the parent's Links section. The INDEX has no way to surface a shipped parent's living descendants, so revivals and follow-ups effectively orphan their ancestors from history.

Introduce a new optional frontmatter field `parent: feat-<slug>` on child features. The field is OPTIONAL on independent features and REQUIRED on revivals (of an abandoned parent), follow-ups (of a shipped parent), and deliberate iterations (v2s of any parent). The INDEX generator parses the field, builds a lineage tree, and renders descendants under their ancestors so shipped or archived parents surface their living children to readers.

Out of scope:

- Multi-parent features (merging two prior features into one). Single parent only.
- Mid-feature branching (an active feature spawning a child before it ships). The required-when-parent-relationship-exists rule applies regardless of parent status, but tooling assistance focuses on the shipped/abandoned case.
- Automatic detection of revivals via slug similarity or content matching. The human or agent sets `parent:` explicitly.
- A lint that warns "you reused a slug from archive without setting parent"; could be useful but not part of this feature.

## Plan

1. ~~Promote idea, create this file (status: active).~~
2. ~~Bump spec to v0.4: copy `spec/v0.3` to `spec/v0.4`, update header, add `parent` to §4 (frontmatter), add lineage semantics in §6 (status lifecycle), update §11 (INDEX) to require lineage rendering, update §13 (implementation requirements), version footer. Update `spec/README.md` with v0.4 entry.~~
3. ~~Bump skill to 0.4.0: `SKILL.md` frontmatter (`spec_version: "0.4"`, `skill_version: 0.4.0`), universal conventions (frontmatter wording, parent rule).~~
4. ~~Update workflows: `promote-idea.md` (set parent when reviving an archived slug or following up on shipped work), `ship-feature.md` (no change), `archive-feature.md` (preserve parent field on move).~~
5. ~~Update templates: `templates/feature.md` documents the optional parent field with a commented example.~~
6. ~~Update examples: add a small parent demonstration in one example, or a comment showing usage.~~ **Deferred:** the spec Appendix A worked example and the commented `parent:` line in `templates/feature.md` are sufficient demonstration; inventing fake lineage between the existing example features (Tessera webhook-retries and rate-limit-public-api) would have been contrived.
7. ~~Update all three index scripts (`logbook_index.py`, `.sh`, `.exs`) to parse `parent:`, build the lineage tree, and render a "Lineage" section in `INDEX.md` after the per-status tables. Behavior must stay identical across the three.~~
8. ~~Update `CHANGELOG.md` with spec v0.4 and skill 0.4.0 entries.~~
9. ~~Update `LOGBOOK/notes.md` with the design patterns learned here.~~
10. ~~Regenerate `LOGBOOK/features/INDEX.md`, verify lineage section renders (with no lineage yet, the section will be empty or absent).~~
11. ~~Ship: status to shipped, final decisions log entry.~~

## Decisions

### 2026-05-11

- **Decision:** `parent` is a single-valued frontmatter field, not a list. One feature has at most one parent.
- **Why:** Multi-parent introduces ambiguity (which parent's descendant section claims the child?) and is rarely the right model anyway. The "merge two ideas into one feature" case is better expressed by listing both ancestors in `## Links` while choosing one as the canonical parent. If real demand emerges, a multi-parent extension can ship later.
- **Impact:** Spec §4.3 defines `parent: feat-<slug>` as a string. Index scripts assume one parent per child. Trees are pure n-ary trees, not DAGs.

### 2026-05-11

- **Decision:** `parent` is OPTIONAL on independent features and REQUIRED whenever a feature is a revival, follow-up, or iteration of a prior feature. The MUST applies at the spec layer.
- **Why:** Making it always-OPTIONAL would let revivals continue to orphan their ancestors, the exact problem this feature solves. Making it always-REQUIRED would force every new feature to declare orphanhood explicitly, which is noise. Required-when-relationship-exists captures the intent: if there is a lineage, the spec demands it be recorded.
- **Impact:** Spec §4.3 marks `parent` REQUIRED on revivals/follow-ups/iterations and OPTIONAL otherwise. Skill workflow `promote-idea.md` prompts for parent when slug collides with archive or matches a recently shipped slug pattern. Lint cannot fully enforce the rule (intent is the author's), but tooling can warn on archive-slug collisions.

### 2026-05-11

- **Decision:** Lineage is rendered as a dedicated "Lineage" section at the end of `INDEX.md`, not as a column in the per-status tables.
- **Why:** A column would clutter the common case (most features have no lineage) and would force readers to scan two places (the table and the column). A dedicated section presents lineage as trees, which is what the original idea asked for ("render a lineage tree"), and keeps the per-status tables clean. The section is omitted when there is no lineage to display.
- **Impact:** Index scripts gain a "Lineage" rendering pass. The section enumerates each root that has at least one descendant and renders the tree as a nested markdown list. Per-status tables are unchanged.

### 2026-05-11

- **Decision:** Spec bump to v0.4 rather than additive within v0.3.
- **Why:** Adding `parent` could be framed as additive (§4.3 already allows unknown fields), but the lineage rendering requirement in §11 and the conformance requirement in §13 are new behavior, not just a new field. Pre-1.0 minor versioning permits the bump and the prior `feat-mandatory-auto-candidates` work set the pattern: when a feature introduces new required behavior, bump MINOR. v0.4 is additive vs v0.3 (no field renamed, no required field removed), so it is backwards-compatible in the looser sense even though conformance changes.
- **Impact:** New `spec/v0.4/` directory. `spec/v0.3/` remains frozen. Skill bumps to 0.4.0 targeting spec v0.4. v0.3 implementations remain conforming with v0.3 LOGBOOKs but do not provide lineage rendering.

### 2026-05-11

- **Decision:** Shipped on 2026-05-11.
- **Why:** Spec v0.4 normative text complete (§4.3 parent, §6.4 lineage, §11.2 INDEX lineage section, §13.9 implementation requirements, Appendix A worked example). Claude Code skill 0.4.0 implements the new behavior: all three index scripts (Python, bash, Elixir) parse the `parent` field, scan `archive/` so archived parents resolve, build a children-by-parent tree, and render a `## Lineage` section after the per-status tables. `promote-idea.md` prompts for `parent` on revival/follow-up. `archive-feature.md` preserves `parent` on move. `templates/feature.md` documents the optional field. CHANGELOG and notes updated. Em-dash gate clean across all touched files (a `grep -rln` for U+2014 returns nothing under `spec/v0.4`, `LOGBOOK`, `CHANGELOG.md`, `skills/claude-code`).
- **Impact:** Implementations targeting spec v0.4 MUST honor §13.9 lineage handling. v0.3 LOGBOOKs without any `parent` value remain conforming with v0.4. The three out-of-scope items in this feature's Intent (multi-parent, mid-feature branching, automatic revival detection, lint for slug-collision warnings) were auto-surfaced to `LOGBOOK/candidates.md` per spec v0.3 §12.4 trigger `out-of-scope` on 2026-05-11.

## Links

- Branch: `feat-parent-frontmatter` (work happens on `main`)
- PR: TBD
- Related ideas: `LOGBOOK/ideas.md` entry from 2026-05-11
- Related features: `feat-agent-proposed-ideas` and `feat-mandatory-auto-candidates` set the precedent for "spec bump for new required behavior". Neither has a parent relationship to this feature; this feature is independent.
- Related spec sections: v0.3 §4 (frontmatter), §6.2 (revival of abandoned), §11 (INDEX), §13 (implementation requirements). All bumped in v0.4.
- Shipped: 2026-05-11
