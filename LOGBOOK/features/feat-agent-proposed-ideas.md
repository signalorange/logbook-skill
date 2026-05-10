---
status: draft
branch: feat-agent-proposed-ideas
---

# Agent-proposed candidate ideas with human triage

## Intent

Today the spec forbids implementation agents from writing to `LOGBOOK/ideas.md` without an explicit user request (spec v0.1 §7.1 and §12.3). This protects the human inbox from clutter, but loses passing thoughts agents have during work (e.g. "we should normalize this header" or "the auth flow could be a separate module"). Design an opt-in mechanism for agents to surface candidate ideas separately, gated by a human triage step that promotes or drops candidates into the canonical dated `ideas.md` entries.

Out of scope: changing the existing human capture workflow, replacing `ideas.md`, or auto-promoting candidates without human review.

## Plan

1. Pick the candidate channel. Three shapes are on the table:
   a. Separate file (e.g. `LOGBOOK/candidates.md` or `LOGBOOK/ideas-candidates.md`).
   b. Separate section inside `ideas.md` (e.g. `## Candidates (agent-proposed)` above the dated entries).
   c. Per-entry frontmatter or marker flag (e.g. each candidate is a bullet tagged `(candidate)`).
2. Decide triage timing. Options: end-of-session prompt, on-demand command (`triage candidates`), passive (humans review when they choose).
3. Specify candidate format. At minimum: date proposed, the candidate text, the originating context (workflow, branch, conversation hint). Optional: agent identifier, confidence, related feature.
4. Define promote/reject outcomes. Promotion moves the candidate into a dated `ideas.md` entry; rejection deletes it (or moves to a `candidates-archive.md`?). Decide whether the audit trail matters.
5. Decide scope. Is this a spec change (bumps to v0.2) or an implementation-level convention that does not require spec movement? If spec, draft the §7.x and §12.x deltas.
6. Update the Claude Code skill workflows: extend `capture-idea.md` or add `surface-candidate.md` and `triage-candidates.md`. Update `daily-use.md` to reference the new flow at session-end.
7. Add an example flow under `skills/claude-code/examples/` showing a session where an agent surfaces a candidate, the human triages it later, and it lands in `ideas.md`.
8. Update `LOGBOOK.md` (root) of any project adopting this with a one-line opt-in note, since this is opt-in by spec design.

## Decisions

<!-- Append-only log of non-trivial choices. Newer entries at the bottom. Do not edit prior entries. -->

## Links

- Branch: `feat-agent-proposed-ideas`
- PR: TBD
- Related ideas: `LOGBOOK/ideas.md` entry from 2026-05-10
- Related features: none yet
- Related spec sections: v0.1 §7.1 (append-only), §7.4 (root LOGBOOK.md), §12.3 (write guardrails)
