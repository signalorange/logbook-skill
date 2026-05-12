# LOGBOOK convention, v0.4

**Status:** Active
**Version:** 0.4
**Date:** 2026-05-11
**Editor:** SignalOrange and LOGBOOK contributors
**Changes from v0.3 (additive):** Adds `parent: feat-<slug>` as a recognized optional frontmatter field for expressing feature lineage (revivals, follow-ups, iterations). §4 restructured: §4.2 still defines the two REQUIRED fields (`status`, `branch`); new §4.3 defines `parent` and its semantics; former §4.3 becomes §4.4; former §4.4 becomes §4.5. New §6.4 defines lineage relationships (revival, follow-up, iteration) and the rule that `parent` MUST be set whenever such a relationship exists. §11 expanded with a Lineage section requirement for generated `INDEX.md`. New §13.9 records the corresponding implementation requirement. v0.3 LOGBOOKs remain conforming with v0.4 because `parent` is OPTIONAL except when a lineage relationship exists; v0.3 implementations remain conforming with v0.3 LOGBOOKs but do not render lineage. Pre-1.0 minor versioning per `spec/README.md`.

## Abstract

LOGBOOK is a markdown-based convention for organizing project context, specifications, decisions, and learnings inside a software repository. Its goal is to give AI coding agents (and human collaborators) a consistent, predictable place to read and write project knowledge, replacing the ad-hoc mix of `TODO.md`, `AGENTS.md`, `CLAUDE.md`, scattered `specs/`, and freeform notes that accumulate over time.

## 1. Introduction and conformance

### 1.1 Scope

This specification defines:

- The required and optional files and directories that constitute a LOGBOOK.
- The shape and meaning of frontmatter on feature files.
- Lifecycle status values and permitted transitions.
- Append-only constraints on certain files.
- Filename and date grammars.
- Markdown and encoding requirements.
- The requirements an implementation (a harness skill, plugin, or tool) MUST meet to claim conformance with this version.

This specification does **not** define:

- The exact wording of any human-authored content.
- The user-interface a harness presents.
- Workflows, prompts, or orchestration logic implementations may layer on top.

### 1.2 Audience

- **Project maintainers** adopting LOGBOOK in a repository.
- **Implementers** building LOGBOOK support for an AI coding harness.
- **Tool authors** building auxiliary tooling (index generators, linters, dashboards).

### 1.3 Conformance language

The key words MUST, MUST NOT, REQUIRED, SHALL, SHALL NOT, SHOULD, SHOULD NOT, RECOMMENDED, MAY, and OPTIONAL in this document are to be interpreted as described in [BCP 14](https://www.rfc-editor.org/info/bcp14) (RFC 2119 and RFC 8174) when, and only when, they appear in all capitals, as shown here.

A repository is **conforming** if its `LOGBOOK.md` and `LOGBOOK/` tree (when present) satisfy the requirements in sections 3 through 12. An implementation is **conforming** if it satisfies the requirements in section 13.

## 2. Terminology

- **Project**: A software repository or, in a monorepo, a sub-package that maintains its own LOGBOOK.
- **LOGBOOK**: The convention defined by this document. When typeset in monospace (`LOGBOOK.md`, `LOGBOOK/`), refers specifically to the file or directory of that name.
- **Harness**: An AI coding tool that reads or writes LOGBOOK content (Claude Code, Cursor, Aider, Goose, and others).
- **Agent**: An autonomous or assisted process running inside a harness, typically powered by an LLM, that interacts with the project.
- **Implementation**: A harness-specific module (skill, plugin, ruleset, integration) that implements LOGBOOK support per section 12.
- **Feature**: A unit of project work tracked by a single file under `LOGBOOK/features/`.
- **Idea**: A short, dated, append-only entry in `LOGBOOK/ideas.md` representing a not-yet-promoted thought.
- **Candidate**: A short, dated, append-only entry in `LOGBOOK/candidates.md` representing an agent-surfaced thought that has not yet been triaged into the canonical inbox. Each candidate is tagged with one of four trigger categories (`deferred`, `alternative`, `out-of-scope`, `out-of-band`). See section 12.
- **Trigger**: One of four categories defined in section 12.4 that requires implementations to surface a candidate (`deferred`, `alternative`, `out-of-scope`, `out-of-band`).
- **Decision**: An append-only dated entry inside a feature file's `## Decisions` section recording a non-trivial choice.
- **Note**: An entry in `LOGBOOK/notes.md` capturing a transferable pattern, anti-pattern, gotcha, or glossary term.
- **Slug**: A short identifier matching the grammar in section 5.2.
- **Alias**: A small redirect file (e.g. `CLAUDE.md`, `AGENTS.md`) at the repo root that points harnesses at `LOGBOOK.md`.
- **Triage**: The human action of moving a candidate from `candidates.md` to `ideas.md` (promotion) or removing it from `candidates.md` (rejection). See section 12.6.

## 3. File and directory layout

### 3.1 Required files

A conforming LOGBOOK repository MUST contain a file named `LOGBOOK.md` at the repository root (or, in a monorepo per-package adoption, at the package root).

When the `LOGBOOK/` directory exists (see 3.2), the following files MUST also exist:

- `LOGBOOK/ideas.md`
- `LOGBOOK/notes.md`
- `LOGBOOK/candidates.md` (added in v0.3; see section 12)

### 3.2 Optional directory

A conforming LOGBOOK repository MAY contain a `LOGBOOK/` directory adjacent to `LOGBOOK.md`. When present, it has the structure:

```
LOGBOOK/
  ideas.md
  notes.md
  candidates.md         (required since v0.3; see section 12)
  features/
    INDEX.md            (optional; see section 11)
    feat-<slug>.md      (zero or more)
    archive/
      feat-<slug>.md    (zero or more)
```

If `LOGBOOK/features/` is present, it MAY contain feature files matching the filename grammar in section 5.1.
If `LOGBOOK/features/archive/` is present, it MAY contain archived feature files matching the same grammar.
The `INDEX.md` file inside `LOGBOOK/features/` is optional; see section 11.

### 3.3 Aliases

A repository SHOULD provide aliases at the repo root for harnesses that look for a different filename. The recommended set is:

- `CLAUDE.md`
- `AGENTS.md`

Each alias file SHOULD contain a single line redirecting the reader to `LOGBOOK.md`. Implementations MAY use `Read LOGBOOK.md` as the canonical alias content. Additional content beyond the redirect line is allowed but discouraged.

If a harness expects a different filename (e.g. `.cursorrules`), an alias MAY be added for that harness using the same one-line redirect convention.

### 3.4 Forbidden modifications

Implementations MUST NOT silently rewrite, reorder, or delete entries in `LOGBOOK/ideas.md`, `LOGBOOK/candidates.md`, or in any feature file's `## Decisions` section. See section 7 (append-only constraints) and section 12 (candidates).

## 4. Frontmatter

### 4.1 Where frontmatter applies

YAML frontmatter is REQUIRED on every feature file under `LOGBOOK/features/` and `LOGBOOK/features/archive/`. It is OPTIONAL on all other LOGBOOK files (root `LOGBOOK.md`, `ideas.md`, `notes.md`, templates, examples).

### 4.2 Required fields

Every feature file's frontmatter MUST include exactly these two fields:

- `status`: one of the values defined in section 6.1.
- `branch`: a string matching `feat-<slug>` where `<slug>` follows the grammar in section 5.2. The slug part MUST equal the slug part of the filename.

```yaml
---
status: active
branch: feat-rate-limit-public-api
---
```

### 4.3 Parent (lineage)

A feature file MAY include a `parent` field naming an existing feature file by its slug:

```yaml
---
status: active
branch: feat-rate-limit-v2
parent: feat-rate-limit-public-api
---
```

The `parent` value MUST equal the slug portion of an existing feature filename (in either `LOGBOOK/features/` or `LOGBOOK/features/archive/`). The value MUST follow the slug grammar in §5.2, prefixed by `feat-`. Self-reference is forbidden: a feature's `parent` MUST NOT equal its own slug.

`parent` is REQUIRED whenever the child feature stands in a **lineage relationship** to another feature, as defined in §6.4 (revival, follow-up, iteration). `parent` is OPTIONAL on features that are independent of any prior feature.

Each feature has at most one `parent`. Multi-parent expressions (lists, comma-separated values) MUST NOT be used. A child that legitimately descends from multiple ancestors records its canonical ancestor in `parent` and additional ancestors in the `## Links` section.

The `parent` field is a recognized OPTIONAL field of this spec; implementations MUST parse it when present. Implementations encountering a `parent` value that does not resolve to an existing feature file SHOULD warn the user but MUST NOT fail.

### 4.4 Additional fields

Implementations and projects MAY add fields beyond `status`, `branch`, and `parent` as long as they do not change the meaning of the recognized fields. Examples that have been seen in the wild: `archived`, `pr`, `shipped_on`. Such fields are not part of this spec; tools that do not understand them MUST ignore them but MUST preserve them when rewriting the file.

### 4.5 Parsing

The frontmatter block is delimited by `---` lines at the very start of the file and after the last frontmatter line. Implementations MUST tolerate trailing whitespace on delimiter lines but MUST NOT require it.

## 5. Filename grammar

### 5.1 Feature filenames

Feature files under `LOGBOOK/features/` and `LOGBOOK/features/archive/` MUST match the regular expression:

```
^feat-[a-z0-9]+(-[a-z0-9]+)*\.md$
```

In words: the literal `feat-`, followed by one or more lowercase ASCII letter or digit groups separated by single hyphens, followed by `.md`.

The portion between `feat-` and `.md` is the **slug**.

### 5.2 Slug grammar

A slug:

- MUST consist of lowercase ASCII letters (`a-z`), digits (`0-9`), and hyphens.
- MUST NOT start or end with a hyphen.
- MUST NOT contain consecutive hyphens.
- MUST NOT contain whitespace, punctuation, or non-ASCII characters.
- SHOULD be 2 to 5 hyphen-separated tokens.
- SHOULD be human-readable (descriptive, not a hash or number).

### 5.3 Other LOGBOOK file naming

Files inside `LOGBOOK/` other than feature files SHOULD use lowercase, hyphen-separated names (e.g. `ideas.md`, `notes.md`). The names `LOGBOOK.md`, `INDEX.md`, `CLAUDE.md`, and `AGENTS.md` are intentional exceptions to this rule because they predate the convention or carry external significance.

## 6. Status lifecycle

### 6.1 Allowed status values

The `status` field on a feature file MUST be one of:

- `draft`: idea has been promoted into a feature file but no work has started.
- `active`: work is underway.
- `shipped`: feature is complete and merged or otherwise deployed.
- `abandoned`: work was started or planned but will not be completed.

Implementations MUST treat any other value as an error and SHOULD warn the user.

### 6.2 Permitted transitions

The following transitions are permitted:

```
draft   -> active     (work begins)
draft   -> shipped    (feature was small enough to ship without active phase)
draft   -> abandoned  (decided not to pursue)
active  -> shipped    (work completed)
active  -> abandoned  (work stopped without shipping)
```

The following transitions are NOT permitted by this spec:

```
shipped -> any other status
abandoned -> any other status
```

A shipped or abandoned feature is terminal. To revive an abandoned feature, create a new feature file with a new slug and link to the prior file in `## Links`.

### 6.3 Archive

Files in `LOGBOOK/features/` with `status: shipped` or `status: abandoned` MAY be moved to `LOGBOOK/features/archive/` to reduce noise in tooling. The recommended (but not required) trigger is shipping date older than 90 days. Archived feature files retain their existing frontmatter unchanged, including any `parent` value (§4.3).

### 6.4 Lineage relationships

A feature stands in a **lineage relationship** to another feature when it is one of the following:

- **Revival:** the new feature picks up work from a parent whose status is `abandoned`. The new file uses a new slug (`feat-<slug>` MUST NOT collide with the abandoned file). The relationship MUST be expressed by setting `parent: feat-<abandoned-slug>` on the new file.
- **Follow-up:** the new feature extends, fixes, or builds on a parent whose status is `shipped`. The new file uses a new slug. The relationship MUST be expressed by setting `parent: feat-<shipped-slug>` on the new file.
- **Iteration:** the new feature is a deliberate next version of a parent (often a v2 rewrite) whose status is `shipped` or, less commonly, `active`. The new file uses a new slug. The relationship MUST be expressed by setting `parent: feat-<prior-slug>` on the new file.

When any of the three relationships exists, the child feature MUST set `parent` per §4.3. Independent features (no relationship to a prior file) MUST NOT set `parent`.

The parent file is unchanged by the act of being parented. In particular, a `shipped` or `abandoned` parent remains terminal (§6.2); its decisions log and frontmatter are not edited. Discovery of descendants is the responsibility of the INDEX (§11.2).

Multi-step lineage is allowed (a child can itself become a parent). The resulting structure is a tree per parent.

## 7. Append-only files and sections

### 7.1 ideas.md

`LOGBOOK/ideas.md` is **append-only**. Implementations MUST NOT delete, reword, or reorder existing entries. Implementations MUST NOT write to this file unless the user has explicitly requested an idea capture. To supersede a prior entry, append a new entry referencing the original date.

### 7.2 Decisions sections

Inside any feature file, the `## Decisions` section is **append-only**. Implementations MUST NOT delete or reword prior dated entries. New entries are added at the end of the section. To supersede a prior decision, append a new dated entry that explicitly references the prior date.

### 7.3 Other sections

All other sections in feature files (`## Intent`, `## Plan`, `## Links`, etc.) are not append-only. Implementations MAY edit them, but SHOULD prefer additive edits (e.g. striking completed plan items with `~~strikethrough~~` rather than deleting them).

### 7.4 Root LOGBOOK.md

The root `LOGBOOK.md` file encodes project conventions and is human-curated. Implementations MUST show a proposed diff and obtain user confirmation before writing to this file (except for purely additive scaffolding during initial bootstrap).

## 8. Date format

All dates in LOGBOOK files MUST use ISO 8601 calendar dates in `YYYY-MM-DD` form. Examples: `2026-05-10`, `2025-12-31`.

Relative dates ("yesterday", "last week", "next sprint") MUST NOT appear in any LOGBOOK file. Implementations and human authors MUST resolve relative dates to absolute calendar dates at the time of writing.

Date headings inside `LOGBOOK/ideas.md` and inside the `## Decisions` section of feature files use the formats:

- Ideas: `## YYYY-MM-DD`
- Decisions: `### YYYY-MM-DD`

Implementations MUST NOT include time-of-day, time zones, or sub-day precision in date headings.

## 9. Markdown and encoding

### 9.1 Format

All LOGBOOK files MUST be valid CommonMark-compatible Markdown encoded as UTF-8. Implementations MAY rely on common Markdown extensions (tables, fenced code blocks, strikethrough) widely supported by GitHub-flavored Markdown.

### 9.2 Em-dash prohibition

LOGBOOK files MUST NOT contain the Unicode character U+2014 (EM DASH). The character is reserved by this spec to enable simple regex-based linting against AI-generated text. Authors and implementations MUST use one of the following alternatives:

- Comma
- Parentheses
- Middle dot (`·`, U+00B7)
- Restructured sentence

Note: the Unicode character U+2013 (EN DASH) is not prohibited but is discouraged in body text.

### 9.3 Other markdown rules

- Files SHOULD use consistent heading hierarchy (start at `#`, no level skips).
- Code blocks SHOULD be fenced with triple backticks rather than indented.
- Files SHOULD NOT contain trailing whitespace on lines.
- Files SHOULD end with a single newline.

## 10. Reading order

Implementations that load LOGBOOK content into an agent's context at session start SHOULD read in the following order, stopping if a referenced file does not exist:

1. `LOGBOOK.md` (root). Project conventions defined here override anything in this spec or in any implementation default.
2. `LOGBOOK/notes.md`, when the work is non-trivial.
3. The feature file matching the current branch (`LOGBOOK/features/feat-<slug>.md`), when the current branch matches the `feat-<slug>` pattern.
4. `LOGBOOK/features/INDEX.md`, when needed to answer a question about the broader feature landscape.

Implementations MUST NOT read `LOGBOOK/ideas.md` proactively. They MAY read it only in response to an explicit user request.

## 11. INDEX.md (optional)

### 11.1 Generation

`LOGBOOK/features/INDEX.md`, when present, is a generated dashboard of feature files grouped by status. It is OPTIONAL.

If an implementation generates `INDEX.md`, the file:

- MUST be derived solely from the contents of `LOGBOOK/features/` (excluding `INDEX.md` itself and excluding `archive/` for the active sections).
- MUST be regeneratable from scratch (no human-authored content embedded).
- SHOULD include a generation timestamp at the top.
- SHOULD group features into sections by status: Active, Draft, Recently shipped (last 90 days), Older shipped, Abandoned.
- SHOULD sort within each group by last-touched date, descending.

Whether `INDEX.md` is committed to version control is a project-level choice and SHOULD be recorded in the project's `LOGBOOK.md`.

### 11.2 Lineage section

When at least one feature file in scope has a `parent` field (§4.3), the generated `INDEX.md` MUST include a `## Lineage` section after the per-status sections. The Lineage section enumerates each **root** of a lineage tree (a feature with at least one descendant and itself no `parent`, OR a feature whose own `parent` is missing from the scanned files) and renders the tree as a nested markdown list.

Each rendered node SHOULD include the feature title, a link to its file (or to its archive path when archived), and its status. A reasonable shape is:

```markdown
## Lineage

- [Rate limiting on the public API](feat-rate-limit-public-api.md) (shipped)
  - [Rate limiting v2](feat-rate-limit-v2.md) (active)
    - [Per-tenant quotas](feat-per-tenant-quotas.md) (draft)
```

Archived parents MUST be linked to their `archive/` path. Cycles MUST NOT occur given §4.3 (no self-parent) and the single-parent rule; implementations encountering a cycle MUST report an error and SHOULD list the offending files.

When no feature has a `parent` value, the Lineage section MAY be omitted entirely, or rendered as an empty section with a placeholder line.

## 12. Candidate ideas (required, auto-surfaced)

This section defines `LOGBOOK/candidates.md`, a REQUIRED file in every conforming v0.3 LOGBOOK. Implementation agents MUST surface candidates automatically when one of the four triggers in §12.4 fires. Triage remains a human action (§12.7). Per-entry user confirmation is not required; per-session batch summary is (§12.8).

### 12.1 Purpose

Implementation agents continuously form thoughts that are not the current task: alternatives considered and not chosen, plan items deferred, items explicitly out of scope, and out-of-band observations. Without a sanctioned destination, these thoughts are lost. `candidates.md` is that destination, leaving an audit trail of "considered but not pursued" that humans can later promote into the canonical `ideas.md` or drop.

### 12.2 File location and presence

The file MUST be located at `LOGBOOK/candidates.md` (sibling of `ideas.md` and `notes.md`). The file is REQUIRED in every conforming LOGBOOK that has a `LOGBOOK/` directory (per §3.1).

### 12.3 Bootstrap and presence

Implementations MUST create `candidates.md` during bootstrap. The minimum valid content is:

```markdown
# Candidates

<!--
Agent-surfaced candidates awaiting human triage. See LOGBOOK spec §12.
-->
```

If a v0.3 implementation encounters a `LOGBOOK/` directory missing `candidates.md` (e.g. a v0.2 project being upgraded), it MUST create the file before any other write operation in the session and MUST notify the user.

### 12.4 Auto-surface triggers

Implementations MUST surface a candidate when any of the following triggers fires. These are the only required triggers; implementations MAY define additional ones in their own documentation.

- **`deferred`**: A plan item is being struck (`~~text~~`) without being completed, because the agent or user is choosing not to do it in this feature. The candidate captures what was deferred and why.
- **`alternative`**: During spec design, feature design, or technical decision-making, an option is considered and rejected in favor of another. The candidate captures the rejected alternative.
- **`out-of-scope`**: A feature's `## Intent` section enumerates "Out of scope" items. Each such item is surfaced as a candidate when the feature file is first written. Subsequent additions to the Out of scope list also surface.
- **`out-of-band`**: An agent forms a passing thought during work that is unrelated to the current task. Detection is the agent's judgment.

Triggers are NOT required to fire on items already captured elsewhere in the LOGBOOK (in `ideas.md`, in another feature file, or already in `candidates.md`). Implementations SHOULD deduplicate against the existing LOGBOOK before surfacing.

### 12.5 Entry format

Each candidate entry is a single bullet under a date heading using the same date format as §8:

```
## YYYY-MM-DD

- <candidate text>. (trigger: <category>, source: <context>, agent: <name>)
```

The `trigger` field is REQUIRED and MUST be one of the four enum values defined in §12.4 (`deferred`, `alternative`, `out-of-scope`, `out-of-band`). The `source` field is REQUIRED and SHOULD identify the originating feature, workflow, or file path. The `agent` field is REQUIRED and MUST be a stable identifier for the implementation (e.g. `claude-code`, `cursor`, `aider`).

Implementations MUST NOT use multi-line entries or sub-bullet structure for candidates; one bullet per candidate keeps triage scannable.

### 12.6 Append-only

`LOGBOOK/candidates.md` is append-only, mirroring §7.1 for `ideas.md`. Implementations MUST NOT delete, reword, or reorder existing entries. The only legitimate removal of a candidate is the human triage action defined in §12.7.

### 12.7 Triage (human)

Triage is a human action. Two outcomes are defined:

- **Promote**: The human moves the candidate text into a dated entry in `LOGBOOK/ideas.md`. The original entry is removed from `candidates.md` (this is the one allowed exception to §12.6). The destination heading in `ideas.md` is the date of promotion (today), not the original candidate date. The trigger and metadata fields MAY be stripped on promotion since `ideas.md` is human-facing.
- **Drop**: The human removes the entry from `candidates.md` without promoting it.

Implementations MAY assist (offer to triage, propose a destination heading, batch-show candidates by trigger or date) but MUST NOT promote or drop candidates without explicit user approval.

### 12.8 Session-end summary

Implementations MUST report surfaced candidates to the user once per session, either at session end or on user request, whichever comes first. The summary MUST include the count and SHOULD include a one-line preview of each candidate. Example:

```
Surfaced 3 candidates this session:
  - (deferred) "Add a CI check for OpenAPI drift" from feat-rate-limit-public-api
  - (alternative) "Use a Lua script in Redis for rate limiting" from feat-rate-limit-public-api
  - (out-of-scope) "Per-tenant quotas" from feat-rate-limit-public-api Intent
```

Implementations MUST NOT delay surfacing to batch with the summary; entries are written to `candidates.md` immediately when triggers fire.

### 12.9 Reading

Implementations MAY read `candidates.md` proactively to enable deduplication (§12.4) and triage suggestions. However, implementations SHOULD NOT inject the full contents of `candidates.md` into agent context unless the user has invoked a triage workflow or the file is small.

### 12.10 Carried-over constraints

Candidates MUST follow:

- The date format defined in §8.
- The markdown and encoding rules in §9 (including the em-dash prohibition in §9.2).
- Project conventions defined in `LOGBOOK.md` per §3.4 in spirit.

## 13. Implementation requirements

An implementation (harness skill, plugin, or integration) is conforming with LOGBOOK v0.4 if and only if it satisfies the following:

### 13.1 Version declaration

The implementation MUST declare the spec version it targets in a discoverable location (e.g. frontmatter `spec_version` field, package metadata, README badge). The declared version MUST match the format defined in `spec/README.md`.

### 13.2 Read behavior

The implementation MUST follow the reading order defined in section 10, including the prohibition on reading `LOGBOOK/ideas.md` proactively.

### 13.3 Write guardrails

The implementation MUST enforce the append-only constraints defined in section 7.

The implementation MUST NOT write to `LOGBOOK.md` (root) without first showing the user the proposed change and obtaining confirmation.

The implementation MUST NOT write to `LOGBOOK/ideas.md` unless the user has explicitly requested an idea capture in the current session.

### 13.4 Frontmatter handling

When writing or modifying feature files, the implementation MUST emit frontmatter conforming to section 4. It MUST preserve any additional unknown frontmatter fields when modifying existing files (per §4.4, "tools that do not understand them MUST ignore them but MUST preserve them when rewriting the file").

### 13.5 Date handling

When writing dates, the implementation MUST emit them in `YYYY-MM-DD` form per section 8. It MUST resolve any user-supplied relative dates ("today", "yesterday") to absolute calendar dates before writing.

### 13.6 Em-dash handling

The implementation MUST NOT emit U+2014 EM DASH characters into any LOGBOOK file. If the implementation generates text via an LLM that may produce em-dashes, it MUST post-process or constrain output to remove them.

### 13.7 Project override

When the project's `LOGBOOK.md` defines a convention that conflicts with this spec or the implementation's defaults, the project's convention MUST take precedence, except that the project MAY NOT relax the requirements in sections 4 (frontmatter, including §4.3 parent), 5 (filename grammar), 6.4 (lineage), 7 (append-only), 8 (dates), or 9.2 (em-dashes). These are spec-level invariants.

### 13.8 Candidate handling

Implementations targeting spec v0.4 (which subsumes v0.3 candidate handling) MUST:

(a) Create `LOGBOOK/candidates.md` during bootstrap per §12.3.
(b) Surface candidates automatically when any §12.4 trigger fires (`deferred`, `alternative`, `out-of-scope`, `out-of-band`). Per-entry user confirmation is NOT required.
(c) Use the entry format defined in §12.5, including the REQUIRED `trigger`, `source`, and `agent` fields.
(d) Honor §12.6 append-only when writing candidates.
(e) Honor §12.7 triage rules: never promote or drop a candidate without explicit user approval.
(f) Provide a session-end summary per §12.8.
(g) Tolerate v0.2 projects (missing `candidates.md`) by creating the file before any other write and notifying the user, per §12.3.

Candidate-surfacing is no longer optional in v0.3; an implementation that does not surface candidates does NOT conform with this spec.

### 13.9 Lineage handling

Implementations targeting spec v0.4 MUST:

(a) Parse the `parent` frontmatter field (§4.3) when present, and preserve it across edits per §4.4.
(b) Honor the single-parent rule and the no-self-parent rule defined in §4.3.
(c) When generating `INDEX.md` (optional per §11), include a Lineage section per §11.2 if any feature in scope has a `parent` value.
(d) When promoting an idea to a feature where the slug or text indicates a revival (slug collides with a file in `archive/`) or a follow-up (user mentions an existing shipped feature by name), prompt the user to set `parent` on the new file. The implementation MUST NOT set `parent` unilaterally without confirmation.
(e) Warn the user when a `parent` value does not resolve to an existing feature file (§4.3), without failing.

Lineage rendering is REQUIRED only of implementations that generate `INDEX.md`. Implementations that do not generate the INDEX are unaffected by §11.2 but still MUST satisfy (a), (b), (d), and (e).

## 14. Versioning of this spec

This document is **v0.4**. Pre-1.0 versions may introduce backwards-incompatible changes between minor releases. From v1.0 onward, breaking changes increment MAJOR. See [`../README.md`](../README.md) for full versioning policy.

Implementations SHOULD pin to a specific MINOR version and update deliberately when a new MINOR ships.

## Appendix A. Example feature file

```markdown
---
status: active
branch: feat-rate-limit-public-api
---

# Rate limiting on the public API

## Intent

Two enterprise customers triggered an outage by accidentally running a 50-thread
import script. We need per-IP rate limits on all public routes.

## Plan

1. Pick a limiter library.
2. ~~Implement on `/v1/*` with a 600/min sliding window.~~
3. Add `Retry-After` and `X-RateLimit-*` headers.

## Decisions

### 2026-03-04

- **Decision:** Use `@fastify/rate-limit` with a Redis store.
- **Why:** Library handles sliding-window counting; custom script saves latency
  but cost of correctness bugs is high.
- **Impact:** Adds Redis dependency to public API path (already present for jobs).

## Links

- Branch: `feat-rate-limit-public-api`
- PR: TBD
```

An iteration of the same work, several months later:

```markdown
---
status: active
branch: feat-rate-limit-v2
parent: feat-rate-limit-public-api
---

# Rate limiting v2: per-tenant quotas

## Intent

The shipped `feat-rate-limit-public-api` rate-limits by IP. Customer feedback
shows that real abuse comes from authenticated bursts, not anonymous traffic,
so we need per-tenant quotas layered on top of the existing per-IP limiter.
```

## Appendix B. Example ideas.md entry

```markdown
# Ideas

## 2026-04-12

- Rate-limit the public API by IP, not by token.
- Add a `Retry-After` header on 429 responses.

## 2026-05-02

- Webhook delivery retries with exponential backoff. (supersedes 2026-03-15
  idea about manual retry button)
```

## Appendix C. Example alias file

`CLAUDE.md` at the repo root:

```
Read LOGBOOK.md
```

## Appendix D. Example candidates.md entry

```markdown
# Candidates

<!--
Agent-surfaced candidates awaiting human triage. See LOGBOOK spec §12.
-->

## 2026-05-09

- Normalize the auth header parsing into a single helper. (trigger: out-of-band, source: feat-rate-limit-public-api review, agent: claude-code)
- The migration script could batch by tenant to reduce lock contention. (trigger: out-of-band, source: feat-webhook-retries decisions log, agent: claude-code)
- Use a Lua script in Redis for rate limiting. (trigger: alternative, source: feat-rate-limit-public-api decision 2026-03-04, agent: claude-code)

## 2026-05-10

- Consider a CLI subcommand for index regen instead of a separate script. (trigger: deferred, source: feat-cli-tools plan item 4, agent: claude-code)
- Per-tenant quotas. (trigger: out-of-scope, source: feat-rate-limit-public-api Intent, agent: claude-code)
```

## Appendix E. Reference regular expressions

```
feature filename:   ^feat-[a-z0-9]+(-[a-z0-9]+)*\.md$
slug:               ^[a-z0-9]+(-[a-z0-9]+)*$
date:               ^[0-9]{4}-[0-9]{2}-[0-9]{2}$
ideas heading:      ^## [0-9]{4}-[0-9]{2}-[0-9]{2}$
candidate heading:  ^## [0-9]{4}-[0-9]{2}-[0-9]{2}$
decision heading:   ^### [0-9]{4}-[0-9]{2}-[0-9]{2}$
em-dash check:      [\x{2014}]   (a match indicates a violation)
```

## Acknowledgments

LOGBOOK draws on conventions familiar to anyone who has maintained a long-running codebase: ADRs, project journals, lab notebooks, and the documentation patterns that emerge organically when AI agents are asked to remember things across sessions. Thanks to the early adopters who pushed back on each iteration.
