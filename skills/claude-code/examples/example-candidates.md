<!--
Example: a populated LOGBOOK/candidates.md after agents have surfaced
thoughts during work. The Tessera project (see example-LOGBOOK-root.md)
opted in to the candidate channel by adding a Conventions line.

Per spec v0.2 section 12, candidates are append-only; the only allowed
removal is the human triage action defined in section 12.6 (promote to
ideas.md or drop). A triage session would later move some of these to
LOGBOOK/ideas.md and remove the rest.

The file lives at LOGBOOK/candidates.md (sibling of ideas.md and notes.md).
-->

# Candidates

<!--
Agent-proposed candidates awaiting human triage. See LOGBOOK spec v0.2 §12.
This file is opt-in; its presence indicates the project enables the channel.
-->

## 2026-05-08

- Normalize the auth header parsing into a single helper. (source: feat-rate-limit-public-api review, agent: claude-code)
- The migration script could batch by tenant to reduce lock contention; current SQL holds row locks longer than expected. (source: feat-webhook-retries decisions log, agent: claude-code)

## 2026-05-09

- Consider a CLI subcommand for index regen instead of a separate script per stack. Single entry point, less to remember. (source: workflows/regenerate-index.md review, agent: claude-code)
- We keep referencing `CF-Connecting-IP` in three places; centralize in `src/server/ip.ts` and import from there. (source: feat-webhook-retries diff, agent: claude-code)

## 2026-05-10

- The OpenAPI generator missed two new endpoints in PR #4502; add a CI check that diffs the generated spec against the route table. (source: PR review, agent: claude-code)
- BullMQ retry config is duplicated across three queues; extract a shared `retryPolicy` helper. (source: feat-webhook-retries follow-up read, agent: claude-code)

<!--
Triage outcome (illustrative; not part of the file format):

  - Promote 2026-05-08 #1 → ideas.md (auth-helper) on 2026-05-12.
  - Drop    2026-05-08 #2 (already covered by feat-tenant-isolation).
  - Promote 2026-05-09 #1 → ideas.md (cli-subcommand) on 2026-05-12.
  - Promote 2026-05-09 #2 → ideas.md (cf-connecting-ip-helper).
  - Promote 2026-05-10 #1 → ideas.md (openapi-ci-check).
  - Promote 2026-05-10 #2 → ideas.md (bullmq-retry-policy-helper).

After triage, candidates.md would be empty (just the heading) and the
five promoted entries would appear under a single 2026-05-12 heading
in LOGBOOK/ideas.md.
-->
