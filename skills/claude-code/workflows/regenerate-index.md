# Workflow: regenerate-index

## When to use

`LOGBOOK/features/INDEX.md` is missing, stale, or about to be referenced. Triggered by phrases like "regenerate the index", "refresh INDEX.md", "what features are active", or as a follow-up step to other workflows that change feature status.

## Steps

1. **Pick a script.** Match the project stack:
   - Elixir / Mix project → `scripts/logbook_index.exs` (run with `mix run`).
   - Python project, or unknown stack → `scripts/logbook_index.py` (Python 3, no deps).
   - Bash environment, no Python or Elixir → `scripts/logbook_index.sh`.

   The user can also specify a preference; project conventions in `LOGBOOK.md` may pin one.

2. **Copy the chosen script into the repo** if it is not already there. Common location: `scripts/logbook_index.<ext>` at the repo root, or `LOGBOOK/scripts/` if the project keeps tooling alongside the LOGBOOK. Ask the user where to place it the first time; record the choice in `LOGBOOK.md`.

3. **Make it executable** (sh and py; not needed for exs):
   ```
   chmod +x scripts/logbook_index.sh
   chmod +x scripts/logbook_index.py
   ```

4. **Run the script.** Working directory must be the repo root so it can find `LOGBOOK/features/`.
   - Elixir: `mix run scripts/logbook_index.exs`
   - Python: `./scripts/logbook_index.py` or `python3 scripts/logbook_index.py`
   - Bash: `./scripts/logbook_index.sh`

   Output: writes `LOGBOOK/features/INDEX.md` based on:
   - All `feat-*.md` files under `LOGBOOK/features/` (excluding `INDEX.md`). Archived files in `archive/` are scanned so that lineage rendering can link to archived parents.
   - Frontmatter parse: `status`, `branch`, `parent` (OPTIONAL since spec v0.4 §4.3).
   - First H1 in the file: feature title.
   - File mtime: "last touched" date.
   - Grouping: Active, Draft, Recently shipped (last 90 days), Older shipped (link to archive/), Abandoned.
   - Sort within each group: mtime descending.
   - Lineage: when at least one feature has a `parent` value, a `## Lineage` section is appended after the per-status sections, rendering each lineage tree as a nested markdown list per spec v0.4 §11.2.

5. **Show the resulting `INDEX.md`** to the user. If it looks wrong (counts off, missing features), check:
   - Frontmatter is valid YAML (look for tabs, missing `---`, missing fields).
   - Filenames match the `feat-<slug>.md` convention.
   - Files in `archive/` are correctly excluded (those should not appear in active/draft).

6. **Commit** if the user wants: `git add LOGBOOK/features/INDEX.md && git commit -m "chore(logbook): regenerate index"`. Many projects do not commit `INDEX.md` (it is generated); record the project's choice in `LOGBOOK.md`.

## Output

- `LOGBOOK/features/INDEX.md` reflects the current state of `LOGBOOK/features/`.

## Edge cases

- **Script not yet in the repo:** copy from `scripts/` in this skill's directory. Ask the user where to put it; default to `scripts/` at the repo root.
- **No feature files exist yet:** the script writes a minimal INDEX.md with empty section tables. Acceptable.
- **Frontmatter parse error on a file:** the script should report it (line number, file). Fix the file's frontmatter first, then re-run. Do not fall back silently to no-status.
- **`status` value outside the allowed set (`draft|active|shipped|abandoned`):** treat as draft and warn. Project may have added custom statuses; if so, ask the user to update the script.
- **A feature has no H1:** use the slug as the title and warn.
- **`INDEX.md` is excluded from git via `.gitignore`:** allowed if the project prefers regenerated artifacts to be untracked. Note in `LOGBOOK.md` that the index is local-only.
- **Manual edits to `INDEX.md`:** they will be overwritten on next regen. Tell the user; never preserve manual edits silently.
