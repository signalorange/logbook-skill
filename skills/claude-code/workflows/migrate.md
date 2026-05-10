# Workflow: migrate

## When to use

The repo has accumulated context files (TODO.md, AGENTS.md, CLAUDE.md, NOTES.md, ROADMAP.md, `specs/`, `docs/internal/`, RFCs, etc.) and the user wants to consolidate them into LOGBOOK. This workflow has four phases, each gated by user approval.

## Steps

### Phase 1: Discovery (read-only)

1. **Scan the repo** for existing context files. Look for:
   - Root markdown: `TODO.md`, `TODOS.md`, `AGENTS.md`, `CLAUDE.md`, `NOTES.md`, `ROADMAP.md`, `IDEAS.md`, `DECISIONS.md`, `CHANGELOG.md`.
   - Directories: `specs/`, `docs/internal/`, `notes/`, `rfcs/`, `architecture/`.
   - Hidden conventions: `.cursorrules`, `.aider.conf.yml`, `.github/copilot-instructions.md`.
2. **Read each file** and summarize:
   - Type of content (intent, plan, decisions, learning, mixed).
   - Approximate age (mtime and last commit touching it).
   - Whether it appears actively maintained or stale.
3. **Produce a discovery report** as a markdown table. Show it to the user. Wait for confirmation that the inventory is accurate before proceeding. Ask: "Anything missing from this list?"

### Phase 2: Migration plan (proposal, no writes yet)

4. **Map each file to its LOGBOOK destination:**
   - Forward-looking lists (TODO, ideas) → `LOGBOOK/ideas.md` (one dated entry per source bullet).
   - Per-feature spec or RFC → `LOGBOOK/features/feat-<slug>.md` with frontmatter (`status` inferred: shipped if old and merged, abandoned if stale and not merged, active if recent, draft otherwise).
   - Codebase patterns / how-to-write-code-here / gotchas → `LOGBOOK/notes.md`.
   - Project conventions / stack / non-goals → root `LOGBOOK.md`.
   - Agent-harness instructions (CLAUDE.md, AGENTS.md, .cursorrules) → reduce to `Read LOGBOOK.md` aliases; move substantive content into `LOGBOOK.md` or `notes.md`.
   - Changelog → leave alone (it has its own purpose).
5. **Detect duplicates and conflicts.** If two sources contradict (e.g. CLAUDE.md and AGENTS.md disagree), flag the conflict; do not auto-resolve.
6. **Show the migration plan as a table:** `Source -> Destination -> Action (move | merge | split | leave)`. Wait for user approval. The user may ask to split, merge differently, or leave specific files alone.

### Phase 3: Execution

7. **Bootstrap the LOGBOOK skeleton** if it does not exist (use `bootstrap.md` steps 4 and 5, but skip the user prompts since the project context comes from the existing files).
8. **Process each source file** in the order the user approved:
   - For each migration, use `git mv` when moving wholesale, or write the new content and stage the source file for deletion (do not delete yet).
   - When promoting bullets to ideas, prepend a date heading. If the source had dates, preserve them; otherwise use today's date with a note: "imported from <path> on <today>".
   - When promoting specs to feature files, create `feat-<slug>.md` with the inferred status, copy the original content into `## Plan` and any existing decisions into `## Decisions`. Add a `Links` entry pointing to the source path and original commit.
9. **Update the aliases** (`CLAUDE.md`, `AGENTS.md`) to one-line redirects. If they had unique substantive content, move it into `LOGBOOK.md` or a feature file before truncating.
10. **Show the resulting tree and a unified diff** to the user. Wait for confirmation.

### Phase 4: Cleanup

11. **Propose a cleanup commit** that deletes the now-redundant source files. List exactly which files will be removed. Wait for confirmation.
12. **Stage and commit** in two commits if the repo is a git repo:
    - `chore: migrate scattered context to LOGBOOK` (the new LOGBOOK content + alias updates)
    - `chore: remove sources migrated to LOGBOOK` (the deletions)
    Two commits make rollback easier if something was missed.
13. **Regenerate the index** using `regenerate-index.md` if there are any feature files.

## Output

After this workflow:

- `LOGBOOK.md`, `LOGBOOK/ideas.md`, `LOGBOOK/notes.md`, `LOGBOOK/features/` populated.
- `CLAUDE.md` and `AGENTS.md` reduced to aliases.
- Original sources removed (or left alone where the user requested).
- `LOGBOOK/features/INDEX.md` regenerated.
- Two clean git commits.

## Edge cases

- **Source file is enormous:** propose splitting into multiple feature files or notes sections. Show the proposed split before executing.
- **Source has both ideas and decisions mixed in:** split. Ideas go to `ideas.md` with the original date; decisions go to a feature file's `## Decisions`.
- **No clear feature boundaries in `specs/`:** ask the user how to slice. Do not invent slugs without confirmation.
- **Stale content (no commits in >12 months):** ask the user whether to migrate it, archive it, or drop it.
- **Conflicts between CLAUDE.md and AGENTS.md:** present both; ask which wins. Record the resolution as a decision in the relevant feature or in `notes.md`.
- **CHANGELOG.md:** leave it. LOGBOOK does not replace changelogs.
- **The user wants to keep some sources:** record this in `LOGBOOK.md` under Conventions (e.g. "specs/ remains the source of truth for protocol designs").
