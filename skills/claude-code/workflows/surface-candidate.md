# Workflow: surface-candidate

## When to use

You are an agent (Claude Code) working on something else, and a passing thought arises that is NOT relevant to the current task but might be worth pursuing later. Examples:

- "We should normalize this auth header parsing into a helper."
- "The migration could batch by tenant to reduce lock contention."
- "Consider a CLI subcommand for index regen instead of a separate script."

These are exactly the thoughts that today get lost because §7.1 of the spec forbids you from writing to `ideas.md` without an explicit user request. Use this workflow when the project has opted in to the candidate channel (spec v0.2 §12).

## Hard preconditions

This workflow is OFF by default. It is valid only if BOTH:

1. The current spec target is **v0.2 or later** (your `SKILL.md` declares `spec_version: "0.2"` or higher), AND
2. The project has **opted in** by either:
   - `LOGBOOK/candidates.md` already exists, OR
   - The project's `LOGBOOK.md` records a Convention enabling the candidate channel.

If either condition is not met, you MUST NOT write to `candidates.md`. Drop the thought, or hold it until you can ask the user.

## Steps

1. **Confirm preconditions.** Check for the existence of `LOGBOOK/candidates.md`. If absent, read the project's `LOGBOOK.md` for an opt-in note. If neither, do not proceed; drop the thought.

2. **Decide if it is actually candidate-worthy.** Trivial chatter does not belong in `candidates.md`. A candidate should be:
   - Concrete enough to be revisited later (an outside reader could understand it).
   - Distinct from the current feature's scope (otherwise add to the feature file's `## Plan` instead).
   - Worth the human's triage time (not a duplicate of an existing candidate or idea).

3. **Compose the entry.** One bullet, in the format from spec v0.2 §12.5:
   ```
   - <candidate text>. (source: <context>, agent: claude-code)
   ```
   The text MUST follow the universal conventions (no em-dashes, ASCII-friendly punctuation). The source SHOULD be the current branch, workflow file, or a short cue that helps the human recall the context.

4. **Append, do not edit.** Find or create today's date heading (`## YYYY-MM-DD`) in `candidates.md`. Append the bullet at the bottom of that day's entries. If the file is missing the standard `# Candidates` heading, add it but do nothing else above your entry.

5. **Show the diff** to the user (one new line). Wait for confirmation that the surfacing is appropriate before saving. If the user objects, drop it.

6. **Save.** Do not commit; `candidates.md` is often modified outside of code commits.

7. **Do not loop.** Surface at most one candidate per workflow invocation. If multiple thoughts arise in a session, batch them by re-invoking, not by appending many at once.

## Output

`LOGBOOK/candidates.md` has one new bullet under today's date heading. No other files touched. No commit.

## Edge cases

- **The thought is actually about the current feature:** add it to that feature file's `## Plan` instead, with a strikethrough later if it does not get done. Candidates are for OUT-of-scope thoughts.
- **The thought is a learning, not a future-action:** propose adding it to `notes.md` instead via the diff-and-confirm flow.
- **The user has not opted in but the thought feels valuable:** ask: "I have a passing thought worth capturing. Want me to add it to `candidates.md`? (Would also opt the project in if not already.)" Do not enable opt-in silently.
- **`candidates.md` exists but is empty:** add the `# Candidates` heading and your entry. Show the full new file in the diff.
- **The thought is a security or correctness concern:** do not surface as a candidate; raise it directly with the user. Candidates are for ideas, not bugs.
- **Multiple agents are working on the same project:** the agent name in the entry helps disambiguate. Use a stable identifier (`claude-code`, `cursor`, `aider`, etc.).
