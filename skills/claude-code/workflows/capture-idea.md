# Workflow: capture-idea

## When to use

The user wants to record an idea, possibility, or future-thought into `LOGBOOK/ideas.md`. Triggered by phrases like "log this idea", "I have an idea", "remind me to look at X", "capture this for later", or an explicit request to add to ideas.md.

This is one of the only situations where writing to `ideas.md` is allowed. The trigger MUST be the user's explicit request; never write to `ideas.md` on your own initiative. If the project has opted in to spec v0.2 §12 (the candidate channel), agent-originated thoughts go to `LOGBOOK/candidates.md` instead via `workflows/surface-candidate.md`. Triage from candidates to ideas happens through `workflows/triage-candidates.md`.

## Steps

1. **Confirm scope.** Restate the idea in one or two lines. Ask the user to confirm wording before writing. Example: "Capturing: 'rate-limit the public API by IP, not by token'. Sound right?"
2. **Read `LOGBOOK/ideas.md`** to see the current state.
3. **Find or create today's date heading.** Format: `## YYYY-MM-DD`. If today's heading already exists, append a bullet under it. If not, add a new heading at the bottom of the file.
4. **Append the bullet.** One or two lines. Concrete enough to be revisited later, vague is acceptable (this is an inbox, not a spec).
5. **Show the diff.** Confirm the user is happy.
6. **Save.** Do not commit unless the user asks. `ideas.md` is often modified outside of code commits.

## Output

`LOGBOOK/ideas.md` has one new bullet under today's date heading.

## Edge cases

- **Idea is already a full plan, not an inbox thought:** ask whether to skip ideas.md and go straight to a feature spec via `promote-idea.md`.
- **Multiple ideas at once:** capture them as separate bullets under the same date heading. Do not combine into one mega-bullet.
- **User rephrases mid-capture:** use the latest wording. Show the diff with the final version.
- **Today's heading already exists with prior bullets:** append at the bottom of that day's list. Do not insert mid-list (preserves chronological order within a day).
- **The idea references prior ideas:** add a parenthetical note like `(supersedes 2026-04-12 idea about X)` rather than editing the prior bullet.
- **`ideas.md` is missing entirely:** the LOGBOOK was likely bootstrapped without it. Ask whether to create it. If yes, copy `templates/ideas.md` first, then append.
