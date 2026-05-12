<!--
Template: LOGBOOK/features/feat-<slug>.md

Filename: feat-<slug>.md (lowercase, dash-separated, must match `branch:` field).
Frontmatter: two REQUIRED fields (status, branch). One recognized OPTIONAL
field, `parent: feat-<other-slug>`, set when this feature is a revival of an
abandoned parent, a follow-up to a shipped parent, or a deliberate iteration
(spec v0.4 §4.3 and §6.4). Remove the `parent:` line when the feature is
independent.
-->
---
status: draft
branch: feat-<slug>
# parent: feat-<other-slug>   # uncomment on revivals, follow-ups, iterations
---

# <Feature name>

## Intent

<Two to four sentences. What problem does this solve, for whom, and
why now? Avoid implementation detail here; that goes in Plan.>

## Plan

<Numbered or bulleted breakdown of how to ship this. Coarse is fine
on day one; refine as work progresses. Cross out items with ~~strike~~
when superseded; do not delete (history matters).>

1. <step>
2. <step>
3. <step>

## Decisions

<Append-only log of non-trivial choices made while building. Each entry
is dated YYYY-MM-DD. Newer entries at the bottom. Do not edit prior
entries; supersede with a new dated entry.>

### YYYY-MM-DD

- **Decision:** <what was decided>.
- **Why:** <reasoning, including alternatives considered>.
- **Impact:** <files touched, behavior changed, tradeoffs accepted>.

## Links

- Branch: `feat-<slug>`
- PR: <link or "TBD">
- Related ideas: <`LOGBOOK/ideas.md` date-anchor or "none">
- Related features: <`feat-<other-slug>` or "none">
- External: <issue tracker, design doc, RFC>
