<!--
Example: a populated LOGBOOK/candidates.md after agents have surfaced
thoughts during work on the Tessera project (see example-LOGBOOK-root.md).
The file is REQUIRED in every conforming v0.3 LOGBOOK.

Per spec v0.3 §12, candidates are auto-surfaced when one of four
triggers fires (deferred, alternative, out-of-scope, out-of-band) and
are append-only. The only allowed removal is the human triage action
defined in §12.7 (promote to ideas.md or drop). A triage session would
later move some of these to LOGBOOK/ideas.md and remove the rest.

The file lives at LOGBOOK/candidates.md (sibling of ideas.md and notes.md).
-->

# Candidates

<!--
Agent-surfaced candidates awaiting human triage. See LOGBOOK spec §12.
-->

## 2026-05-08

- Normalize the auth header parsing into a single helper. (trigger: out-of-band, source: feat-rate-limit-public-api review, agent: claude-code)
- The migration script could batch by tenant to reduce lock contention; current SQL holds row locks longer than expected. (trigger: out-of-band, source: feat-webhook-retries decisions log, agent: claude-code)
- Use a Lua script in Redis for rate limiting. (trigger: alternative, source: feat-rate-limit-public-api decision 2026-03-04, agent: claude-code)

## 2026-05-09

- Consider a CLI subcommand for index regen instead of a separate script per stack. (trigger: deferred, source: feat-cli-tools plan item 4, agent: claude-code)
- Per-tenant quotas. (trigger: out-of-scope, source: feat-rate-limit-public-api Intent, agent: claude-code)
- We keep referencing `CF-Connecting-IP` in three places; centralize in `src/server/ip.ts`. (trigger: out-of-band, source: feat-webhook-retries diff, agent: claude-code)

## 2026-05-10

- The OpenAPI generator missed two new endpoints in PR #4502; add a CI check that diffs the generated spec against the route table. (trigger: out-of-band, source: PR review, agent: claude-code)
- BullMQ retry config is duplicated across three queues; extract a shared `retryPolicy` helper. (trigger: deferred, source: feat-webhook-retries plan item 5, agent: claude-code)

<!--
Triage outcome (illustrative; not part of the file format):

  - Promote 2026-05-08 #1 (auth-helper) to ideas.md on 2026-05-12.
  - Promote 2026-05-08 #3 (lua-script-alternative) to ideas.md.
  - Drop    2026-05-08 #2 (already covered by feat-tenant-isolation).
  - Promote 2026-05-09 #1 (cli-subcommand) to ideas.md.
  - Promote 2026-05-09 #2 (per-tenant-quotas) to ideas.md, then immediately to feat-per-tenant-quotas (draft).
  - Promote 2026-05-09 #3 (cf-connecting-ip-helper) to ideas.md.
  - Promote 2026-05-10 #1 (openapi-ci-check) to ideas.md.
  - Promote 2026-05-10 #2 (bullmq-retry-policy-helper) to ideas.md.

After triage, candidates.md would be empty (just the heading) and the
seven promoted entries would appear under a single 2026-05-12 heading
in LOGBOOK/ideas.md (with their trigger/source/agent metadata stripped
per §12.7).
-->
