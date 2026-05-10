# LOGBOOK convention, v0.2

**Status:** Active
**Version:** 0.2
**Date:** 2026-05-10
**Editor:** SignalOrange and LOGBOOK contributors
**Changes from v0.1:** Adds §12 "Candidate ideas (optional, opt-in)", a new optional file `LOGBOOK/candidates.md` for agent-surfaced thoughts that humans triage into the canonical inbox. Renumbers former §12 (Implementation requirements) to §13 and former §13 (Versioning) to §14. Adds §13.8 (candidate handling). Backwards compatible: v0.1 implementations remain conforming because the new file is OPTIONAL and opt-in.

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
- **Candidate**: A short, dated, append-only entry in `LOGBOOK/candidates.md` representing an agent-proposed thought that has not yet been triaged into the canonical inbox. See section 12.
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

### 3.2 Optional directory

A conforming LOGBOOK repository MAY contain a `LOGBOOK/` directory adjacent to `LOGBOOK.md`. When present, it has the structure:

```
LOGBOOK/
  ideas.md
  notes.md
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

Implementations MUST NOT silently rewrite, reorder, or delete entries in `LOGBOOK/ideas.md` or in any feature file's `## Decisions` section. See section 7 (append-only constraints).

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

### 4.3 Additional fields

Implementations and projects MAY add fields beyond `status` and `branch` as long as they do not change the meaning of the required fields. Examples that have been seen in the wild: `archived`, `pr`, `shipped_on`. Such fields are not part of this spec; tools that do not understand them MUST ignore them.

### 4.4 Parsing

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

Files in `LOGBOOK/features/` with `status: shipped` or `status: abandoned` MAY be moved to `LOGBOOK/features/archive/` to reduce noise in tooling. The recommended (but not required) trigger is shipping date older than 90 days. Archived feature files retain their existing frontmatter unchanged.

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

`LOGBOOK/features/INDEX.md`, when present, is a generated dashboard of feature files grouped by status. It is OPTIONAL.

If an implementation generates `INDEX.md`, the file:

- MUST be derived solely from the contents of `LOGBOOK/features/` (excluding `INDEX.md` itself and excluding `archive/` for the active sections).
- MUST be regeneratable from scratch (no human-authored content embedded).
- SHOULD include a generation timestamp at the top.
- SHOULD group features into sections by status: Active, Draft, Recently shipped (last 90 days), Older shipped, Abandoned.
- SHOULD sort within each group by last-touched date, descending.

Whether `INDEX.md` is committed to version control is a project-level choice and SHOULD be recorded in the project's `LOGBOOK.md`.

## 12. Candidate ideas (optional, opt-in)

This section defines `LOGBOOK/candidates.md`, an OPTIONAL file that lets implementation agents surface passing thoughts during work for later human triage. The file is opt-in: in its absence, agents MUST follow the §7.1 rule and MUST NOT write to `ideas.md` without an explicit user request.

### 12.1 Purpose

Implementation agents frequently form passing thoughts while working ("we should normalize this header", "the auth flow could be a separate module", "this test setup is duplicated"). Per §7.1, such thoughts cannot be written to `ideas.md` without an explicit user request, so they are typically lost. `candidates.md` provides a sanctioned channel for these thoughts; humans triage candidates into the canonical inbox at their discretion.

### 12.2 File location and presence

When present, the file MUST be located at `LOGBOOK/candidates.md` (sibling of `ideas.md` and `notes.md`). The file is OPTIONAL. Its absence indicates the project has not opted in to the candidate channel; in that case, §7.1 applies unchanged.

### 12.3 Project opt-in

A project opts in by either:

(a) Creating `LOGBOOK/candidates.md` with at least the standard heading; or
(b) Recording the convention in the project's `LOGBOOK.md` under a Conventions or similar section, indicating that the candidate channel is enabled and which agents may write to it.

In the absence of opt-in, implementations MUST NOT create `candidates.md` proactively. Implementations MAY suggest opt-in to the user; they MUST NOT enable it without explicit confirmation.

### 12.4 Append-only

`LOGBOOK/candidates.md` is append-only, mirroring §7.1 for `ideas.md`. Implementations MUST NOT delete, reword, or reorder existing entries. The only legitimate removal of a candidate is the human triage action defined in §12.6.

### 12.5 Entry format

Each candidate entry is a single bullet under a date heading using the same date format as §8:

```
## YYYY-MM-DD

- <candidate text>. <optional inline metadata>
```

Inline metadata MAY include the originating agent name, the source context (branch, workflow, file path), or any other short cue that helps triage. Recommended form:

```
- <candidate text>. (source: <context>, agent: <name>)
```

Implementations MUST NOT use multi-line entries or sub-bullet structure for candidates; one bullet per candidate keeps triage scannable.

### 12.6 Triage (human)

Triage is a human action. Two outcomes are defined:

- **Promote**: The human moves the candidate text into a dated entry in `LOGBOOK/ideas.md`. The original entry is removed from `candidates.md` (this is the one allowed exception to §12.4). The destination heading in `ideas.md` is the date of promotion (today), not the original candidate date.
- **Drop**: The human removes the entry from `candidates.md` without promoting it.

Implementations MAY assist (offer to triage, propose a destination heading, batch-show candidates) but MUST NOT promote or drop candidates without explicit user approval.

### 12.7 Reading

Implementations MAY read `candidates.md` proactively (unlike `ideas.md` per §10). Reading is needed to know whether triage suggestions are appropriate. However, implementations SHOULD NOT inject the contents of `candidates.md` into agent context unless the user has invoked a triage workflow.

### 12.8 Carried-over constraints

Candidates MUST follow:

- The date format defined in §8.
- The markdown and encoding rules in §9 (including the em-dash prohibition in §9.2).
- Project conventions defined in `LOGBOOK.md` per §3.4 in spirit.

## 13. Implementation requirements

An implementation (harness skill, plugin, or integration) is conforming with LOGBOOK v0.2 if and only if it satisfies the following:

### 13.1 Version declaration

The implementation MUST declare the spec version it targets in a discoverable location (e.g. frontmatter `spec_version` field, package metadata, README badge). The declared version MUST match the format defined in `spec/README.md`.

### 13.2 Read behavior

The implementation MUST follow the reading order defined in section 10, including the prohibition on reading `LOGBOOK/ideas.md` proactively.

### 13.3 Write guardrails

The implementation MUST enforce the append-only constraints defined in section 7.

The implementation MUST NOT write to `LOGBOOK.md` (root) without first showing the user the proposed change and obtaining confirmation.

The implementation MUST NOT write to `LOGBOOK/ideas.md` unless the user has explicitly requested an idea capture in the current session.

### 13.4 Frontmatter handling

When writing or modifying feature files, the implementation MUST emit frontmatter conforming to section 4. It MUST preserve any additional unknown frontmatter fields when modifying existing files (per 4.3, "tools that do not understand them MUST ignore them" implies preservation, not deletion).

### 13.5 Date handling

When writing dates, the implementation MUST emit them in `YYYY-MM-DD` form per section 8. It MUST resolve any user-supplied relative dates ("today", "yesterday") to absolute calendar dates before writing.

### 13.6 Em-dash handling

The implementation MUST NOT emit U+2014 EM DASH characters into any LOGBOOK file. If the implementation generates text via an LLM that may produce em-dashes, it MUST post-process or constrain output to remove them.

### 13.7 Project override

When the project's `LOGBOOK.md` defines a convention that conflicts with this spec or the implementation's defaults, the project's convention MUST take precedence, except that the project MAY NOT relax the requirements in sections 4 (frontmatter), 5 (filename grammar), 7 (append-only), 8 (dates), or 9.2 (em-dashes). These are spec-level invariants.

### 13.8 Candidate handling

Implementations that target spec v0.2 or later and offer candidate-surfacing functionality MUST:

(a) Honor §12.3 opt-in. They MUST NOT create or write to `candidates.md` if the project has not opted in.
(b) Honor §12.4 append-only when writing candidates.
(c) Honor §12.6 triage rules: never promote or drop a candidate without explicit user approval.
(d) Use the entry format defined in §12.5.
(e) Tolerate the absence of `candidates.md` gracefully when the project has not opted in (no warnings, no prompts).

Implementations that do not offer candidate-surfacing functionality remain conforming with this spec; this section's requirements only apply to implementations that surface candidates.

## 14. Versioning of this spec

This document is **v0.2**. Pre-1.0 versions may introduce backwards-incompatible changes between minor releases. From v1.0 onward, breaking changes increment MAJOR. See [`../README.md`](../README.md) for full versioning policy.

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
Agent-proposed candidates awaiting human triage. See LOGBOOK spec v0.2 §12.
This file is opt-in; its presence indicates the project allows agents to
surface candidates here.
-->

## 2026-05-09

- Normalize the auth header parsing into a single helper. (source: feat-rate-limit-public-api, agent: claude-code)
- The migration script could batch by tenant to reduce lock contention. (source: feat-webhook-retries, agent: claude-code)

## 2026-05-10

- Consider a CLI subcommand for index regen instead of a separate script. (source: workflows/regenerate-index.md review, agent: claude-code)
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
