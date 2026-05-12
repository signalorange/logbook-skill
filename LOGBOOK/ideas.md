<!--
LOGBOOK/ideas.md (this repo)

Human-owned inbox for ideas about the LOGBOOK convention itself: spec
clarifications, harness wishlist, FAQ candidates, integrations to consider.
Append-only. Agents must not modify this file unless the user explicitly asks.

Format:
  ## YYYY-MM-DD
  - <short idea, one or two lines>
-->

# Ideas

## 2026-05-10

- Initial inbox for the LOGBOOK convention repo. Capture spec questions and integration wishlist here.
- Surface candidate ideas from implementation agents into the inbox for human triage. Today the spec forbids agents from writing to `ideas.md` without explicit user request (§7.1, §12.3); explore an opt-in mechanism (separate `ideas-inbox.md`, a "Candidates (agent-proposed)" section, or a frontmatter flag) so agents can flag candidates that humans then promote into canonical dated entries. → promoted to `feat-agent-proposed-ideas` on 2026-05-10

## 2026-05-11

- Define a convention for feature iterations: genuine v2s with new Intent, small follow-ups on already-shipped work, and revivals of `abandoned` features. Add a `parent: feat-<slug>` frontmatter field on the child file that the index reader uses to render a lineage tree, so shipped or archived parents surface their descendants back to readers (instead of children being orphaned from history). → promoted to `feat-parent-frontmatter` on 2026-05-11
