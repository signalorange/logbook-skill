# Workflow: triage-candidates

## When to use

The user wants to review agent-proposed candidates in `LOGBOOK/candidates.md` and decide which to promote into the canonical inbox (`ideas.md`) or drop. Triggered by phrases like "triage candidates", "what did the agents propose", "review candidates", "let's clean up candidates.md".

This is a human-driven workflow. Promotion and dropping require explicit per-entry approval; the agent never decides on the human's behalf.

## Steps

1. **Check existence.** If `LOGBOOK/candidates.md` does not exist, tell the user the project has not opted in to the candidate channel (spec v0.2 §12.3). Offer to enable it via `surface-candidate.md` preconditions if they want.

2. **Read `candidates.md`.** Parse the date headings and bullets. Do not read other files yet.

3. **Group and present.** Show the candidates grouped by date heading (newest first), one per line, numbered for easy reference. Format:
   ```
   ## 2026-05-10
     1. <candidate text> (source: ..., agent: ...)
     2. <candidate text> (...)

   ## 2026-05-09
     3. <candidate text> (...)
   ```
   If the list is long (>15), show the most recent 10 and offer to expand.

4. **Ask for triage decisions.** For each candidate the user wants to address, the choices are:
   - **Promote to `ideas.md`**: move the text into a dated entry in `ideas.md` (today's date heading). Remove from `candidates.md`. The user MAY edit the wording on promotion.
   - **Drop**: remove from `candidates.md` without promoting.
   - **Skip**: leave as-is.

   Accept user decisions in any form (numbered list, free-form, batch). Confirm interpretation before writing.

5. **Apply promotions.** For each promoted candidate:
   - Append the (possibly edited) text as a bullet under today's date heading in `LOGBOOK/ideas.md`. If today's heading does not exist, create it at the bottom of the file. Do not modify prior dated headings.
   - Strip the candidate-specific metadata (agent, source) when promoting; the canonical inbox is human-readable, not provenance-tracked. The user MAY ask to keep the source as a parenthetical.
   - Remove the corresponding bullet from `candidates.md`. This is the one removal allowed by §12.4 (the §12.6 triage exception).
   - If a date heading in `candidates.md` is left empty after removal, also remove the heading.

6. **Apply drops.** Remove the corresponding bullets (and emptied date headings) from `candidates.md`.

7. **Show the unified diff** of both `candidates.md` and `ideas.md`. Wait for final confirmation before saving.

8. **Save.** Do not commit unless the user asks. Both files are often modified outside of code commits.

9. **Optional follow-up.** If the user wants any of the just-promoted ideas to become features now, hand off to `promote-idea.md`.

## Output

- `LOGBOOK/ideas.md`: zero or more new bullets under today's date heading.
- `LOGBOOK/candidates.md`: zero or more bullets removed; possibly empty date headings cleaned up.
- No git commit unless requested.

## Edge cases

- **`candidates.md` is empty (only the heading):** report "no candidates to triage" and exit.
- **A candidate is actually a duplicate of something already in `ideas.md`:** drop it. Note the duplicate in the conversation so the user is aware; do not edit the prior `ideas.md` entry.
- **A candidate is a duplicate of another candidate:** drop one, surface the duplication in conversation.
- **The user wants to edit the wording before promoting:** allowed. Show the proposed promotion text and confirm.
- **The user wants to demote an `ideas.md` entry to `candidates.md`:** not supported. Promotion is one-way. If the user wants to remove an idea, capture a new bullet in `ideas.md` superseding it (per the existing append-only rules).
- **The user wants to "promote all":** allowed but always show the diff first. Do not skip the diff step on bulk promotions.
- **A candidate references the current feature (off-topic at surface time, on-topic now):** promote to the feature file's `## Plan` instead of `ideas.md`. Confirm with the user.
- **`candidates.md` has malformed entries (multi-line, sub-bullets, missing date heading):** report the malformations; do not auto-fix. Ask the user to clean up first.
- **Today's date heading in `ideas.md` is missing:** create it at the bottom. Today's date is the date of promotion, not the candidate's original date.
