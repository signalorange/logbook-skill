# Workflow: ship-feature

## When to use

A feature is merged or otherwise complete. Triggered by phrases like "mark X shipped", "X is done", "feat-<slug> is merged", "ship it". This workflow does three things: flips the status, extracts learnings into `notes.md`, updates the index.

## Steps

1. **Identify the feature.** If the user names it (slug or feature name), find the file. If not, infer from the current branch and confirm. Path: `LOGBOOK/features/feat-<slug>.md`.
2. **Read the feature file end to end.** Pay attention to the `## Decisions` log; that is where transferable learnings come from.
3. **Confirm with the user** that the feature is truly shipped (PR merged, deployed, or otherwise done). If status was `active`, this is a clean transition. If status was `draft` and the user wants to skip directly to shipped, that is fine but unusual; ask "skipping active, going straight to shipped?".
4. **Extract learnings.** Re-read the decisions log and pull out anything that is a transferable pattern, gotcha, or anti-pattern (NOT just feature-specific facts). Examples:
   - "We learned the third-party API rate-limits per IP, not per token." → Gotcha for `notes.md`.
   - "We chose to use cursor pagination because offset paged through 50k rows in 8s." → Pattern for `notes.md` ("Pagination").
   - "We had to add a feature flag because the migration touched 3M rows." → could go in `notes.md` as a Pattern ("Long migrations need feature flags").
   - Feature-specific stuff (what the feature does, how it is configured) stays in the feature file, NOT in notes.
5. **Propose `notes.md` additions** as a diff. Wait for the user to confirm or edit. If the user says nothing should be extracted, that is fine; not every feature yields a transferable lesson.
6. **Update the feature file:**
   - Change `status: active` (or `draft`) to `status: shipped`.
   - Append a final dated entry to `## Decisions` summarizing the ship: "**Decision:** Shipped on YYYY-MM-DD. **Why:** <PR link, deploy date>. **Impact:** <production behavior, metrics if known>."
   - Update `## Links`: replace "PR: TBD" with the actual PR URL if known. Add a "Shipped: YYYY-MM-DD" line.
7. **Apply the `notes.md` additions** if the user approved them. Each entry under the appropriate section (Patterns, Anti-patterns, Gotchas, Glossary). Cite the feature file and PR or commit when relevant.
8. **Suggest regenerating the index** (`regenerate-index.md`).
9. **Suggest archiving** if the feature shipped more than 90 days ago (rare; usually a feature ships today). Otherwise leave it in `features/`; it will get archived later.
10. **Commit** if the user wants: `git add LOGBOOK/ && git commit -m "docs(logbook): ship feat-<slug>"`. Do not commit without confirmation.

## Output

- `LOGBOOK/features/feat-<slug>.md`: `status: shipped`, final decision entry, PR link.
- `LOGBOOK/notes.md`: zero or more new entries with citations to the feature.
- `LOGBOOK/features/INDEX.md`: regenerated.

## Edge cases

- **Feature was never moved from draft to active:** allowed. Add a brief note in Decisions: "skipped active phase; was small enough to ship from draft".
- **Feature was abandoned, not shipped:** use `archive-feature.md` instead with `status: abandoned`.
- **No transferable learnings:** that is fine. Skip the notes.md step entirely; do not invent patterns to fill space.
- **Multiple decisions cite each other (chain of reasoning):** keep the chain in the feature file. Only extract the highest-level pattern to notes.md.
- **PR not yet merged but user wants to mark shipped (e.g. shipped via direct deploy):** allowed; record the deploy mechanism in the final decision entry.
- **Notes.md does not exist:** create it from `templates/notes.md` first.
