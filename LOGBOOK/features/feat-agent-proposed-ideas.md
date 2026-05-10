---
status: shipped
branch: feat-agent-proposed-ideas
---

# Agent-proposed candidate ideas with human triage

## Intent

Today the spec forbids implementation agents from writing to `LOGBOOK/ideas.md` without an explicit user request (spec v0.1 §7.1 and §12.3). This protects the human inbox from clutter, but loses passing thoughts agents have during work (e.g. "we should normalize this header" or "the auth flow could be a separate module"). Design an opt-in mechanism for agents to surface candidate ideas separately, gated by a human triage step that promotes or drops candidates into the canonical dated `ideas.md` entries.

Out of scope: changing the existing human capture workflow, replacing `ideas.md`, or auto-promoting candidates without human review.

## Plan

1. ~~Pick the candidate channel. Three shapes were on the table:~~ separate file (`LOGBOOK/candidates.md`); see decision 2026-05-10.
2. ~~Decide triage timing.~~ On-demand; see decision 2026-05-10.
3. ~~Specify candidate format.~~ Single bullet under date heading with optional inline metadata; spec v0.2 §12.5.
4. ~~Define promote/reject outcomes.~~ Promote moves text to `ideas.md` and removes from `candidates.md`; drop removes only; spec v0.2 §12.6.
5. ~~Decide scope.~~ Spec change to v0.2 (additive, backwards-compatible); see decision 2026-05-10.
6. ~~Update the Claude Code skill workflows~~: added `surface-candidate.md` and `triage-candidates.md`; updated `capture-idea.md` cross-reference, `SKILL.md` decision tree, conventions, and guardrails.
7. Add an example flow under `skills/claude-code/examples/` showing a session where an agent surfaces a candidate, the human triages it later, and it lands in `ideas.md`. **Deferred** to a follow-up; spec Appendix D and the workflow files cover the contract for now.
8. Update `LOGBOOK.md` (root) template of any project adopting this with a one-line opt-in note. **Deferred** to a follow-up; the spec describes opt-in but the templates have not yet been updated.

## Decisions

### 2026-05-10

- **Decision:** Use a separate file `LOGBOOK/candidates.md` rather than a section in `ideas.md` or a per-entry flag.
- **Why:** Keeps `ideas.md` strictly human-owned, preserving the spec §7.1 spirit. A section-based approach would couple agent writes to a human file even with explicit permission. Per-entry flags are fragile, hard to scan, and easy to corrupt. A separate file is greppable, easy to delete wholesale if the experiment fails, and naturally enforces the opt-in via file presence.
- **Impact:** New optional file in spec layout. Required an opt-in mechanism so v0.1 implementations remain conforming.

### 2026-05-10

- **Decision:** Triage is on-demand (user invokes "triage candidates"), not end-of-session prompt, not passive.
- **Why:** Pull model respects user attention and adds zero per-session friction. Session-end prompts become noise quickly when most sessions surface zero candidates. Passive review tends to never happen and the file rots.
- **Impact:** Two workflow files in the skill (`surface-candidate.md` for the agent-write path, `triage-candidates.md` for the human-triage path). No `daily-use.md` changes needed.

### 2026-05-10

- **Decision:** Ship as spec change v0.2 (additive, backwards-compatible), not implementation-only.
- **Why:** The whole point of LOGBOOK is portability of the convention across harnesses. Implementation-only would mean each tool invents its own candidates mechanism and they would not interop. The change can be backwards-compatible because the new file is OPTIONAL and projects must opt in by spec.
- **Impact:** `spec/v0.2/spec.md` created with §12 (Candidates) and §13.8 (impl reqs for candidates). `spec/v0.1/` remains frozen. Skill bumps `spec_version` to 0.2 and `skill_version` to 0.2.0. `spec/README.md` versioning history updated.

### 2026-05-10

- **Decision:** Shipped on 2026-05-10.
- **Why:** Spec v0.2 committed (2939505), skill bump committed (0dc0066), workflows added. Notes extracted to `LOGBOOK/notes.md`. INDEX regenerated. CHANGELOG updated.
- **Impact:** Implementations targeting spec v0.2 may now provide a candidate-surfacing workflow. Projects opt in by creating `LOGBOOK/candidates.md` or recording the convention in their `LOGBOOK.md`. Items 7 and 8 of the plan are deferred to follow-up work; this feature is shipped without them because the contract is defined in the spec and the workflow files.

## Links

- Branch: `feat-agent-proposed-ideas` (no branch was created; work happened on `main`)
- PR: none (single-author repo, work landed via direct commits 2939505, 0dc0066, and the shipping commit for this file)
- Related ideas: `LOGBOOK/ideas.md` entry from 2026-05-10
- Related features: none yet
- Related spec sections: v0.2 §7.1 (append-only), §7.4 (root LOGBOOK.md), §12 (candidates), §13.3 (write guardrails), §13.8 (candidate handling)
- Shipped: 2026-05-10
