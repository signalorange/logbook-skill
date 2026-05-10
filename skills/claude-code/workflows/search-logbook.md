# Workflow: search-logbook

## When to use

The user wants to locate features, decisions, or notes by criteria. Triggered by phrases like "what features are active", "find the feature about X", "show me decisions on Y", "what did we ship in Q1", "any notes on Z".

## Steps

1. **Identify the search dimension** the user is asking about:
   - **Status** ("active features", "what's still draft"): filter `LOGBOOK/features/` by frontmatter `status`.
   - **Recency** ("shipped this month", "recent activity"): filter by mtime or by `## Decisions` date entries.
   - **Branch** ("feat-rate-limit", "what's on the dark-mode branch"): match frontmatter `branch` or filename slug.
   - **Keyword in feature** ("anything about webhooks", "decisions about pagination"): grep across all feature files.
   - **Keyword in notes** ("did we have a note on caching", "patterns about migrations"): grep `LOGBOOK/notes.md`.
   - **Idea history** ("when did we first talk about X"): grep `LOGBOOK/ideas.md` only on explicit user request (the file is human-owned but reading is allowed when asked).

2. **Pick the most efficient tool**:
   - For status filtering: read `LOGBOOK/features/INDEX.md` first if it is up to date. The index already groups by status. If stale or missing, regenerate it (`regenerate-index.md`) or grep `frontmatter status:` directly.
   - For keyword search: `grep -ri "keyword" LOGBOOK/features/ LOGBOOK/notes.md` (adjust paths as needed). Include or exclude `archive/` based on intent; default is to exclude.
   - For dated activity: `git log --since="<date>" -- LOGBOOK/features/` shows when feature files were touched. Combine with reading the relevant `## Decisions` entries.

3. **Run the search.** Use the smallest tool that answers the question. Prefer reading `INDEX.md` to running grep when a status filter would suffice.

4. **Summarize the results**:
   - Status query: list the matching feature names, their slugs, and their `## Intent` first sentence.
   - Keyword query: cite file path and a short snippet for each match. Group by file.
   - Recency query: chronological list with dates and one-line summaries.
   - Always link with relative paths that work in the rendered LOGBOOK (e.g. `[feat-rate-limit](LOGBOOK/features/feat-rate-limit.md)`).

5. **Offer follow-up actions** when relevant: "open feat-X", "promote idea Y", "update decisions on Z", etc.

## Output

A summary message to the user with results, file paths, and optional follow-up suggestions. No files are modified.

## Edge cases

- **`INDEX.md` is stale and the user asked a status question:** mention staleness, suggest regenerating, but answer from a fresh grep so the answer is correct now.
- **Keyword matches across active and archived features:** show both, but separate the sections. Active first, archive labeled.
- **Search returns nothing:** say so plainly. Suggest checking `ideas.md` if the topic might exist as an unpromoted idea (ask before reading ideas.md).
- **Search returns dozens of matches:** show the top 5 to 10 most relevant, then offer to expand. Do not dump 50 grep hits.
- **User asks about decisions in archived features:** allowed; include `archive/` in the grep scope when the user asks about historical decisions specifically.
- **User asks "what is the status of everything":** read `INDEX.md` and present its sections. Do not re-grep unless the index is missing or the user asks for raw data.
- **`ideas.md` query without explicit permission:** ask first. The skill's guardrail is to avoid reading ideas.md proactively; even for search, a request like "any features about X?" should NOT auto-include ideas.md unless the user broadens the scope.
