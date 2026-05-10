# Workflow: bootstrap

## When to use

The repo has no `LOGBOOK.md` at the root, no `LOGBOOK/` directory, and the user wants to start fresh. If the repo already has scattered files (TODO.md, AGENTS.md, CLAUDE.md, NOTES.md, specs/), use `migrate.md` instead.

## Steps

1. **Confirm with the user** that you should bootstrap. Show them the structure that will be created and the files that will be added. Wait for approval.
2. **Detect the stack.** Look at the repo for `package.json`, `mix.exs`, `pyproject.toml`, `go.mod`, `Cargo.toml`, etc. Note language and frameworks. You will use this to fill in the `LOGBOOK.md` template.
3. **Ask the user for** (in one batch, not one at a time):
   - Project name (default: repo directory name).
   - One-line description.
   - One or two non-goals (things this project explicitly does not do).
   - Any project-specific conventions to record beyond the universal ones.
4. **Create the directory structure:**
   ```
   LOGBOOK.md
   LOGBOOK/
     ideas.md
     notes.md
     candidates.md         (REQUIRED since spec v0.3 §12; created empty)
     features/
   ```
5. **Copy the templates** from `templates/` into the new files, filling in:
   - `LOGBOOK.md`: project name, description, stack (from step 2), conventions, non-goals (from step 3), today's date in the Status section.
   - `LOGBOOK/ideas.md`: empty inbox with today's date heading and a placeholder bullet.
   - `LOGBOOK/notes.md`: empty section headers, no content.
   - `LOGBOOK/candidates.md`: minimum content per spec v0.3 §12.3 (single `# Candidates` heading and the standard HTML comment). No date headings yet; agents add them when triggers fire.
6. **Write the aliases** at the repo root, but only if files do not already exist:
   - If `CLAUDE.md` exists: do not overwrite. Tell the user it already has content; ask whether to (a) leave alone, (b) replace with alias and move existing content into `LOGBOOK.md` or `notes.md`, or (c) append `Read LOGBOOK.md` at the top.
   - Same logic for `AGENTS.md`.
   - If neither exists: write `Read LOGBOOK.md` (one line) into both.
7. **Verify by listing** the created tree to the user. Show the file sizes so they can confirm nothing is empty unexpectedly.
8. **Commit** if the repo is a git repo and the user agrees: `git add LOGBOOK.md LOGBOOK/ CLAUDE.md AGENTS.md && git commit -m "chore: bootstrap LOGBOOK"`. Do not commit without confirmation.

## Output

After this workflow, the repo contains:

- `LOGBOOK.md` (root, populated)
- `LOGBOOK/ideas.md`
- `LOGBOOK/notes.md`
- `LOGBOOK/candidates.md` (REQUIRED since spec v0.3)
- `LOGBOOK/features/` (empty directory; add a `.gitkeep` if needed)
- `CLAUDE.md` and `AGENTS.md` aliases (or untouched if they already had content)

## Edge cases

- **`.gitignore` excludes markdown:** rare, but check. If LOGBOOK paths are excluded, propose the `.gitignore` change.
- **Monorepo:** ask whether LOGBOOK lives at the repo root or per-package. Default to repo root unless the user says otherwise.
- **No git:** still create the files; skip the commit step and tell the user.
- **Existing `LOGBOOK.md` from a prior aborted bootstrap:** read it, ask whether to keep, replace, or merge.
- **User wants a custom feature template:** add their fields to `templates/feature.md` only after confirming they want every future feature to inherit them.
