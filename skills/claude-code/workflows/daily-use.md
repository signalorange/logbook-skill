# Workflow: daily-use

## When to use

LOGBOOK exists in the repo and you are working on code with the user. This workflow runs implicitly across the session: on start, during work, on end.

## Steps

### On session start

1. **Read `LOGBOOK.md`** at the repo root. Project conventions there override anything in this skill. If conventions conflict with your defaults, the project wins.
2. **Detect the current branch.** Run `git rev-parse --abbrev-ref HEAD` (or equivalent). If it matches `feat-<slug>`, the corresponding feature file is `LOGBOOK/features/feat-<slug>.md`.
3. **Read the feature file** if it exists. Note the current `## Plan` and the latest entries in `## Decisions`.
4. **Read `LOGBOOK/notes.md`** if the work is non-trivial (more than a one-line fix). Skim Patterns, Anti-patterns, Gotchas relevant to the area you are about to touch.
5. **Do not read `LOGBOOK/ideas.md`.** It is the human inbox; only read it on explicit request.
6. **If the branch is `feat-<slug>` but the file is missing:** ask the user whether to (a) create it now via `promote-idea.md` or `bootstrap.md`-style scaffolding, or (b) proceed without one (acceptable for tiny features).

### During work

7. **When making a non-trivial choice** (e.g. picking between two architectures, accepting a tradeoff, deciding to defer something), append to the feature file's `## Decisions` log. Use today's date. Keep the entry tight: Decision, Why, Impact.
8. **When you discover a transferable pattern, gotcha, or anti-pattern,** propose an addition to `LOGBOOK/notes.md`. Show the proposed diff. Wait for the user to confirm before writing. Do not write to `notes.md` silently.
9. **When the user tosses out an idea** ("we should also do X" or "remind me to look at Y later") and it is not the current feature, ask: "Capture this as an idea?" If yes, run `capture-idea.md`. If no, drop it.
10. **Update the `## Plan`** as steps complete. Strike completed items with `~~`; do not delete them. Add new steps at the end if scope expands.

### On session end (optional)

11. **Surface candidate summary (REQUIRED, spec v0.3 §12.8).** If any candidates were surfaced this session via `surface-candidate.md`, report them to the user as a single batch with count and one-line previews. Format:
    ```
    Surfaced N candidates this session:
      - (<trigger>) "<text>" from <source>
      ...
    ```
    This is the only required report; the user MAY then choose to triage immediately (`triage-candidates.md`) or defer.
12. **Ask whether to summarize.** If the user wants a session log, write a dated decisions entry covering what was done, what was learned, and what is open.
13. **Suggest regenerating the index** if any feature files changed status or were created/archived (`regenerate-index.md`).

## Output

- `LOGBOOK/features/feat-<slug>.md` has fresh `## Decisions` entries reflecting today's work.
- `LOGBOOK/notes.md` has any newly confirmed patterns or gotchas.
- The user has visibility into both, with diffs shown for any non-decision-log writes.

## Edge cases

- **Branch is `main` or has no `feat-` prefix:** there may not be an active feature file. Work without one; if the work warrants a feature file, suggest creating one.
- **Branch matches multiple slugs (e.g. typo or rename):** ask the user which file is canonical. Do not duplicate writes.
- **Feature file's `branch:` field disagrees with the actual branch:** flag it. Either the file was renamed or the branch was. Ask the user which to align to.
- **User requests changes to `ideas.md`:** allowed (explicit request satisfies the guardrail). Still append; do not rewrite history.
- **User refuses to confirm a `notes.md` proposal:** do not write. Move on.
- **A long session accumulates many decisions:** group them under one date heading rather than scattering across multiple. The decisions log is per-day, not per-event.
