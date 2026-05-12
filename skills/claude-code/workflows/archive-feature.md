# Workflow: archive-feature

## When to use

A feature has been shipped for more than 90 days, or is being abandoned. Triggered by phrases like "archive feat-<slug>", "clean up old features", "abandon X", or as a follow-up to `ship-feature.md` for older shipped work.

## Steps

1. **Identify the candidates.** Either the user names a specific feature, or you scan for features that meet archive criteria:
   - `status: shipped` AND last `## Decisions` entry is older than 90 days.
   - `status: abandoned` (move regardless of age).
2. **Show the candidate list** to the user. Format: feature name, current status, last decisions date, file path. Wait for the user to confirm which to archive (allow them to opt out individual files).
3. **Verify `LOGBOOK/features/archive/` exists.** Create it if not. Add a `.gitkeep` if your repo's git config drops empty directories.
4. **For each approved candidate, use `git mv`:**
   ```
   git mv LOGBOOK/features/feat-<slug>.md LOGBOOK/features/archive/feat-<slug>.md
   ```
   This preserves history. Do not `cp` then `rm`.
5. **Optionally update the file's frontmatter:** add an `archived: YYYY-MM-DD` field if your project's `LOGBOOK.md` requests it. The base spec only requires `status` and `branch`, so do not add this unless project conventions ask. **Preserve any `parent` field unchanged** (spec v0.4 §4.3, §6.3); a parent moving to archive does not lose its lineage.
6. **Update internal links.** If other feature files or `notes.md` link to the archived file, the relative path will change (`feat-<slug>.md` → `archive/feat-<slug>.md`). Run a grep across `LOGBOOK/` and update referrers. **Check for child features whose `parent:` points at the archived slug** and update neither the `parent` value (slug stays the same) nor the file (it points by slug, not by path); just verify the index generator will resolve the parent to its archive location.
7. **Regenerate the index** (`regenerate-index.md`). Archived features show up in the "Older shipped" or "Abandoned" sections.
8. **Show the resulting tree** to the user with file counts for `features/` and `features/archive/`.
9. **Commit** if the user wants: `git add LOGBOOK/ && git commit -m "chore(logbook): archive <count> features"`. Two-stage commit is fine if there are many.

## Output

- Archived files live in `LOGBOOK/features/archive/feat-<slug>.md` with git history intact.
- Internal links updated.
- `INDEX.md` regenerated.

## Edge cases

- **Filename collision in archive:** add a year suffix to disambiguate (`feat-<slug>-2024.md`). Note in `## Links` that this is a renamed archive entry.
- **Feature shipped 80 days ago, user wants to archive now:** allowed. The 90-day rule is a default, not a hard cutoff.
- **Multiple features reference each other:** archive together if possible to keep links coherent. If only one is archived, update the surviving file's link to point into `archive/`.
- **User wants to archive a `draft` or `active` feature:** that means abandonment. First flip the status to `abandoned` and add a final decision entry explaining why. Then archive.
- **No `archive/` directory yet:** create it; not an error.
- **`git mv` fails because the file is not tracked:** the file was never committed. Just move it normally and stage; warn the user that no prior history will be preserved.
