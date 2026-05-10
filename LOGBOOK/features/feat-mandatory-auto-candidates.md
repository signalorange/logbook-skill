---
status: active
branch: feat-mandatory-auto-candidates
---

# Mandatory candidates with automatic surfacing

## Intent

The just-shipped `feat-agent-proposed-ideas` (spec v0.2) made `LOGBOOK/candidates.md` opt-in and required per-entry user confirmation. In practice this means projects do not benefit from the feature unless they actively turn it on, and even then agents wait on the user before writing. This loses the entire population of "considered but not pursued" thoughts that should leave a paper trail: deferred plan items, alternatives skipped during spec design, items called "out of scope" in feature Intents, and out-of-band thoughts during work.

Reverse the design for spec v0.3: make `candidates.md` REQUIRED in every conforming LOGBOOK, and require implementations to surface candidates automatically when one of four defined triggers fires. Triage stays human-driven. Per-session batch summary preserves user visibility without per-entry interruption.

Out of scope (and therefore candidates per this feature's own logic, once shipped):

- Auto-promotion of candidates to `ideas.md` (still human-only).
- Triage UX beyond what `triage-candidates.md` already provides (batch promote/drop, ML-assisted dedup, etc.).
- Cross-project candidates aggregation.

## Plan

1. Create new feature file (this one), status: active.
2. Spec v0.3: copy v0.2, then:
   a. §3.1 add `candidates.md` to required files when `LOGBOOK/` exists.
   b. §12 retitle "(required, auto-surfaced)".
   c. §12.2 file REQUIRED (was OPTIONAL).
   d. §12.3 rewrite as "Bootstrap and presence" (no opt-in; explain the file MUST be created at bootstrap time).
   e. §12.5 entry format gains a `trigger` field with one of four enum values.
   f. NEW §12.X "Auto-surface triggers" defining the four categories.
   g. NEW §12.X "Session-end summary" requiring implementations to report N surfaced candidates.
   h. §13.8 rewrite: MUST surface on triggers, MUST batch-summarize, no opt-in check.
   i. Versioning footer bumps to v0.3.
3. spec/README.md: current version → 0.3, history entry.
4. Skill 0.3.0: SKILL.md frontmatter, decision tree, conventions, guardrails.
5. Rewrite `workflows/surface-candidate.md`: no preconditions; trigger-based; silent write; session-end summary expectation.
6. Update `workflows/triage-candidates.md`: file always present (no "absent" branch).
7. Update `workflows/bootstrap.md`: create `LOGBOOK/candidates.md` alongside `ideas.md` and `notes.md`.
8. Update `workflows/capture-idea.md`: cross-reference still applies but adjust language (no opt-in qualifier).
9. Update `templates/LOGBOOK.md`: remove the "off by default" bullet.
10. Update `examples/example-LOGBOOK-root.md`: remove the "Candidate channel: enabled" bullet (now redundant).
11. Update skill `README.md` compatibility line.
12. Update CHANGELOG.
13. Add notes.md learnings (the v0.2 → v0.3 reversal is itself a transferable lesson).
14. Regenerate INDEX.
15. Ship: status to shipped, decisions log, final commit.

## Decisions

### 2026-05-10

- **Decision:** Reverse the v0.2 design: candidates is mandatory and auto-surfaced, not opt-in and gated.
- **Why:** Opt-in plus per-entry confirmation in v0.2 meant the feature would rarely be used. The whole point of `candidates.md` is to leave a paper trail of "considered but not pursued"; that trail must be created without per-event friction. Mandatory presence ensures every conforming project has the channel; auto-surface ensures the channel is actually populated. Triage remains human-driven, so users still control what becomes a canonical idea.
- **Impact:** Spec bumps to v0.3 (breaking change to v0.2; pre-1.0 minor break is permitted by versioning policy). Implementations MUST detect four trigger categories (deferred, alternative, out-of-scope, out-of-band) and write candidates without per-entry confirmation. Per-session batch summary preserves audit visibility.

### 2026-05-10

- **Decision:** File presence is REQUIRED at the spec layer, not just at the implementation layer.
- **Why:** Putting the requirement in §3.1 (alongside `ideas.md` and `notes.md`) makes a v0.3 LOGBOOK structurally identifiable and means linters / index generators can assume the file exists. If presence were only an implementation requirement, projects could end up with implementations disagreeing about whether the file should exist.
- **Impact:** §3.1 lists `candidates.md` as required when `LOGBOOK/` exists. Bootstrap workflow creates it. Migration workflow ensures it exists.

### 2026-05-10

- **Decision:** Auto-surface uses a per-session batch summary, not silent-no-summary.
- **Why:** Silent-no-summary loses visibility entirely; the user only sees candidates when they explicitly triage, which may never happen. Batch summary at session end is one prompt per session (not per entry), preserves audit, and keeps the user informed without interrupting work mid-flow.
- **Impact:** New §12.X requires implementations to display surfaced candidates at session end (or on user request). Adds "Surfaced N candidates this session" to the session-end checklist in `daily-use.md`.

## Links

- Branch: `feat-mandatory-auto-candidates` (will not create branch; work happens on main)
- PR: none (single-author repo)
- Related ideas: this work was directly requested by the user, not promoted from `ideas.md`
- Related features: `feat-agent-proposed-ideas` (shipped 2026-05-10) — this feature reverses its central design choice; the prior feature's implementation is being substantially rewritten here, but the decisions log on the prior feature is preserved per spec §7.2 (append-only, terminal status §6.2)
- Related spec sections: v0.3 §3.1, §12 (entirely rewritten), §13.8 (rewritten)
