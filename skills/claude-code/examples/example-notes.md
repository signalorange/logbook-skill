<!--
Example: a populated LOGBOOK/notes.md for the Tessera project.

These are real-feeling entries extracted from shipped features (see
example-shipped-feature.md). Notes are transferable: they help anyone
working in the area, not just the feature that surfaced them.
-->

# Notes

## Patterns

- **Allowlist via config, not headers.** Trust boundaries are clearer when expressed as IP allowlists in env config than as "trusted client" HTTP headers. Headers are spoofable; allowlists are auditable. Cited from `feat-rate-limit-public-api` (PR #4421).
- **Long migrations need feature flags.** Any data migration touching more than ~100k rows should run as a flagged script outside the normal job queue. BullMQ becomes a bottleneck at scale, and you want kill-switch granularity. Cited from `feat-webhook-retries` (decision dated 2026-05-08).
- **Service functions, not raw Prisma in handlers.** Every DB write goes through `src/services/*.ts`. Handlers compose services. This makes audit logging, tenant scoping, and testing consistent. Anti-example: PR #3992 (since refactored).
- **`{ data, error }` envelope.** Every public API response is `{ data, error }`. `error` is `null` on success, `data` is `null` on error. Forces clients to handle both branches and keeps OpenAPI clean.

## Anti-patterns

- **Mocking the database in integration tests.** We tried this in late 2025; mocked tests passed while real migrations failed in production. Migration test from PR #3854. Use the real test DB; performance is acceptable.
- **In-memory rate limiting on a multi-instance deploy.** Each instance saw only its share of traffic, so the limit was effectively N times the configured value. Always use a shared store (Redis) for cross-instance counters.

## Gotchas

- **Cloudflare and `X-Forwarded-For`.** When a request arrives through Cloudflare, `X-Forwarded-For` is rewritten and may not contain the original client IP. Use `CF-Connecting-IP` instead. Discovered during `feat-rate-limit-public-api` load testing.
- **BullMQ `attempts` counts the first try.** `attempts: 6` means 1 initial + 5 retries, not 6 retries. Off-by-one bug fixed in PR #4198.
- **Prisma `@updatedAt` on bulk updates.** `prisma.update` triggers `@updatedAt`; `prisma.executeRaw` does not. If you bulk-update via raw SQL, set `updated_at = NOW()` explicitly.

## Glossary

- **DLQ:** Dead-letter queue. Events that exhausted retries land here for human inspection. Currently a Postgres table; may move to a dedicated queue later.
- **Tenant cap:** Per-customer rate limit override, separate from the per-IP limit. Configured in the admin UI. See `feat-per-tenant-quotas` (draft).
- **Tessera:** The project itself. Named after the small tiles that make up a mosaic; each customer integration is a tile in the larger picture.
