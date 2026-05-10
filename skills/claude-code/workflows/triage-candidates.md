# Workflow: triage-candidates

## When to use

The user wants to review agent-surfaced candidates in `LOGBOOK/candidates.md` and decide which to promote into the canonical inbox (`ideas.md`) or drop. Triggered by phrases like "triage candidates", "what did the agents surface", "review candidates", "let's clean up candidates.md", or as a follow-up to the session-end summary.

This is a human-driven workflow. Promotion and dropping require explicit per-entry approval; the agent never decides on the human's behalf (spec v0.3 §12.7).

## Steps

1. **Read `candidates.md`.** It MUST exist in every v0.3 LOGBOOK (per §12.2). If somehow missing, create it from the §12.3 minimum content first, then report "no candidates to triage".

2. **Group and present.** Show the candidates grouped by date heading (newest first), one per line, numbered for easy reference. Optionally also offer grouping by `trigger` category if the list is long. Format:
   ```
   ## 2026-05-10
     1. (deferred)     "Add CI check for OpenAPI drift" from feat-rate-limit-public-api
     2. (out-of-scope) "Per-tenant quotas" from feat-rate-limit-public-api Intent

   ## 2026-05-09
     3. (alternative)  "Use Lua script for rate limiting" from feat-rate-limit-public-api decision 2026-03-04
   ```
   If the list is long (>15), show the most recent 10 and offer to expand.

3. **Ask for triage decisions.** For each candidate the user wants to address:
   - **Promote to `ideas.md`**: move the text into a dated entry in `ideas.md` (today's date heading). Remove from `candidates.md`. The user MAY edit the wording on promotion; the trigger and metadata fields are stripped on promotion (per §12.7) since `ideas.md` is human-facing.
   - **Drop**: remove from `candidates.md` without promoting.
   - **Skip**: leave as-is.

   Accept user decisions in any form (numbered list, free-form, batch). Confirm interpretation before writing.

4. **Apply promotions.** For each promoted candidate:
   - Append the (possibly edited) text as a bullet under today's date heading in `LOGBOOK/ideas.md`. If today's heading does not exist, create it at the bottom of the file. Do not modify prior dated headings.
   - Strip the trigger, source, and agent fields. The user MAY ask to keep the source as a parenthetical.
   - Remove the corresponding bullet from `candidates.md`. This is the one removal allowed by §12.6 (the §12.7 triage exception).
   - If a date heading in `candidates.md` is left empty after removal, also remove the heading.

5. **Apply drops.** Remove the corresponding bullets (and emptied date headings) from `candidates.md`.

6. **Show the unified diff** of both `candidates.md` and `ideas.md`. Wait for final confirmation before saving.

7. **Save.** Do not commit unless the user asks. Both files are often modified outside of code commits.

8. **Optional follow-up.** If the user wants any of the just-promoted ideas to become features now, hand off to `promote-idea.md`.

## Output

- `LOGBOOK/ideas.md`: zero or more new bullets under today's date heading.
- `LOGBOOK/candidates.md`: zero or more bullets removed; possibly empty date headings cleaned up.
- No git commit unless requested.

## Edge cases

- **`candidates.md` is empty (only the heading):** report "no candidates to triage" and exit.
- **A candidate is a duplicate of something already in `ideas.md`:** drop it. Note the duplicate in the conversation; do not edit the prior `ideas.md` entry.
- **A candidate is a duplicate of another candidate:** drop one, surface the duplication in conversation. (Implementations SHOULD have prevented this per §12.4 deduplication, but legacy entries from earlier versions may slip through.)
- **The user wants to edit the wording before promoting:** allowed.
- **The user wants to demote an `ideas.md` entry to `candidates.md`:** not supported. Promotion is one-way.
- **The user wants to "promote all":** allowed but always show the diff first.
- **A candidate references the current feature (off-topic at surface time, on-topic now):** promote to the feature file's `## Plan` instead of `ideas.md`. Confirm with the user.
- **`candidates.md` has malformed entries (multi-line, sub-bullets, missing trigger field, missing date heading):** report the malformations; do not auto-fix. Ask the user to clean up first.
- **Today's date heading in `ideas.md` is missing:** create it at the bottom. Today's date is the date of promotion, not the candidate's original date.
- **The user wants to filter by trigger** ("show me only `out-of-scope`"): allowed. Filter the presentation in step 2; triage choices and outputs unchanged.
