# Workflow: promote-idea

## When to use

The user wants to turn an entry from `LOGBOOK/ideas.md` into a real feature spec, OR is starting a new feature directly without an idea phase. Triggered by phrases like "promote idea X", "start a spec for X", "let's actually build X", "create feature feat-<slug>".

## Steps

1. **Identify the source idea.** If the user named it, find the matching bullet in `ideas.md`. If not, ask which entry. If there is no idea entry (user is starting fresh), skip steps 2 and 9.
2. **Quote the idea back to the user** to confirm scope: "You want to promote this entry from `<date>`: '<bullet text>'. Right?"
3. **Pick a slug.** Lowercase, dash-separated, descriptive but short (typically 2 to 4 words). Examples: `rate-limit-public-api`, `dark-mode`, `webhook-retries`. Confirm the slug with the user; do not guess unilaterally.
4. **Check for collisions.** Search `LOGBOOK/features/` and `LOGBOOK/features/archive/` for an existing `feat-<slug>.md`. If one exists, propose a variant (e.g. add a year suffix or a more specific qualifier).
5. **Create `LOGBOOK/features/feat-<slug>.md`** from `templates/feature.md`:
   - Frontmatter: `status: draft`, `branch: feat-<slug>`.
   - `# <Feature name>`: human-readable title (not the slug).
   - `## Intent`: 2 to 4 sentences. Use the idea text as a starting point; expand only if the user provides more context.
   - `## Plan`: leave with placeholder bullets, OR fill in if the user has a clear plan in mind.
   - `## Decisions`: empty (no decisions yet on day one).
   - `## Links`: branch name, "PR: TBD", and a back-link to the idea: ``Related ideas: `LOGBOOK/ideas.md` entry from YYYY-MM-DD`` (only if step 1 found an idea).
6. **Update the source idea** in `ideas.md` to mark it promoted. Append (do not rewrite the original bullet) a sub-bullet or trailing note: `→ promoted to feat-<slug> on YYYY-MM-DD`.
7. **Show the new feature file and the ideas.md diff** to the user. Wait for confirmation.
8. **Optionally create the git branch** if the user wants to start work immediately: `git checkout -b feat-<slug>`. Do not push.
9. **Suggest regenerating the index** since a new feature file was added (`regenerate-index.md`).

## Output

- `LOGBOOK/features/feat-<slug>.md` exists with `status: draft`.
- `LOGBOOK/ideas.md` has a promotion marker on the source idea (if applicable).
- Optionally: a new git branch `feat-<slug>`.
- Optionally: `INDEX.md` regenerated.

## Edge cases

- **Idea is too vague to promote:** ask the user to elaborate first, then write the Intent. Do not invent intent.
- **Slug is taken in archive:** still use it if it is genuinely a revival of the prior work, and note in Intent: "This revives the abandoned `feat-<slug>` from YYYY-MM-DD; see archive." Otherwise pick a fresh slug.
- **User wants to promote multiple ideas into one feature:** allowed. List all source ideas in the `## Links` section.
- **User wants to start a spec without going through ideas.md:** allowed. Skip the ideas.md update; everything else proceeds normally.
- **Status should be `active`, not `draft`:** if the user is going to start work immediately and a branch is being created, ask whether to set status to `active` directly. The default is `draft`; bump to `active` when work actually begins.
