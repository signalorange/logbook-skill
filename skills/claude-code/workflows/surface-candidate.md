# Workflow: surface-candidate

## When to use

A candidate-trigger fires during work. Per spec v0.3 §12.4, the four required triggers are:

| Trigger | Fires when |
|---|---|
| `deferred` | A plan item is being struck (`~~text~~`) without being completed; you or the user is choosing not to do it in this feature. |
| `alternative` | During spec design, feature design, or technical decision-making, an option is considered and rejected in favor of another. |
| `out-of-scope` | A feature's `## Intent` enumerates "Out of scope" items. Each is surfaced when the feature file is first written, and again when items are added to the list. |
| `out-of-band` | An agent forms a passing thought during work that is unrelated to the current task. Detection is the agent's judgment. |

Surfacing is REQUIRED in v0.3, automatic, and silent. There is no per-entry user confirmation. A session-end batch summary (see `daily-use.md`) reports what was surfaced.

## Preconditions

`LOGBOOK/candidates.md` MUST exist. If you encounter a v0.2-era LOGBOOK without the file, create it first per spec v0.3 §12.3 and notify the user before proceeding with any other work.

## Steps

1. **Recognize the trigger.** Identify which of the four categories applies. If a single thought fits multiple categories, prefer the most specific in this priority order: `out-of-scope`, `deferred`, `alternative`, `out-of-band`.

2. **Deduplicate.** Before writing, check whether the same candidate already exists in:
   - `LOGBOOK/candidates.md` (any date heading).
   - `LOGBOOK/ideas.md` (any date heading).
   - The current feature file's `## Plan` or `## Decisions`.
   - Other open feature files' Intent or Plan, if relevant.

   If a near-duplicate exists, do not surface. Per §12.4 implementations SHOULD deduplicate.

3. **Compose the entry.** One bullet, exact format from spec v0.3 §12.5:
   ```
   - <candidate text>. (trigger: <category>, source: <context>, agent: claude-code)
   ```
   - **`<candidate text>`**: A single sentence. Concrete enough that a human triaging next month can act on it without conversation context. No em-dashes (per §9.2).
   - **`<category>`**: One of `deferred`, `alternative`, `out-of-scope`, `out-of-band`. Required.
   - **`<context>`**: The feature file, workflow, decision, or PR that surfaced this. Required.

4. **Append, do not edit.** Find or create today's date heading (`## YYYY-MM-DD`) in `candidates.md`. Append the bullet at the bottom of that day's entries.

5. **Save silently.** Do NOT show a per-entry diff to the user. Do NOT request confirmation. The session-end summary handles user visibility.

6. **Track for summary.** Record the candidate (text, trigger, source) so the session-end summary in `daily-use.md` can report it.

7. **Continue your work.** Surfacing should not interrupt the current task.

## Output

`LOGBOOK/candidates.md` has one new bullet under today's date heading. The session's surface log is incremented by one.

## Edge cases

- **The thought is actually about the current feature:** add it to that feature file's `## Plan` instead. Candidates are for OUT-of-task thoughts. (Caveat: when later striking that plan item without completing it, surface as `deferred`.)
- **The thought is a security or correctness concern:** do not surface. Raise it directly with the user. Candidates are for ideas, not bugs or risks.
- **Many triggers fire in rapid succession:** surface each, one bullet per trigger. Do not batch into multi-line entries (§12.5 forbids).
- **Trigger source is ambiguous:** prefer the most upstream one (e.g. an Intent's Out-of-scope is the source, not the workflow that discovered it).
- **Trigger fires on a candidate already in `candidates.md` from a prior session:** skip; deduplication includes prior days.
- **`candidates.md` is missing (v0.2 project):** create it from the §12.3 minimum content, notify the user, then proceed.
- **The user explicitly says "do not surface this":** honor; drop the thought, do not write. The user's instruction overrides the auto-surface rule per §12.7 spirit.
- **A thought that would be a candidate also belongs in a feature file's Decisions log:** write to both. Candidates capture "what we did not do here"; Decisions capture "what we chose, with reasoning". A rejected alternative belongs in both places.
