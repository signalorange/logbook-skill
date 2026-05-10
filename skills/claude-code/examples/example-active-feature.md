<!--
Example: an active feature in mid-flight.

Project: Tessera (see example-LOGBOOK-root.md). Filename in a real repo
would be LOGBOOK/features/feat-webhook-retries.md.
-->
---
status: active
branch: feat-webhook-retries
---

# Webhook delivery retries

## Intent

When a customer's webhook endpoint returns 5xx or times out, Tessera currently drops the event after one attempt. Customers have asked for at-least-once delivery with retries. The goal is to add an exponential-backoff retry policy (max 6 attempts over 24 hours) and a dead-letter queue surfaced in the admin UI. Out of scope: ordering guarantees, replay UI for customers (see `feat-webhook-replay`).

## Plan

1. ~~Add `webhook_attempts` table (event_id, attempt_n, status, response_code, error, attempted_at).~~
2. ~~Wrap the existing `deliverWebhook` job in a BullMQ job with `attempts: 6, backoff: { type: 'exponential', delay: 30s }`.~~
3. Surface attempt history in the admin UI (`/webhooks/:id/deliveries`).
4. Add a "Retry now" button on failed events.
5. Move events that exhaust attempts to a dead-letter table; expose a count in the dashboard header.
6. Backfill existing failures into the new schema (one-time migration).
7. Update OpenAPI spec; ship to staging; canary on the smallest tenant first.

## Decisions

### 2026-05-02

- **Decision:** Use BullMQ's built-in retry mechanism instead of rolling our own scheduler.
- **Why:** BullMQ already manages exponential backoff with jitter, and we use it elsewhere. Rolling our own would duplicate state machines and add a failure mode (stale jobs in our DB but not in Redis).
- **Impact:** Retry config lives in code, not in the DB. The `webhook_attempts` table records attempts but does not drive the schedule.

### 2026-05-04

- **Decision:** Cap attempts at 6 over 24h, not 10 over 72h as initially proposed.
- **Why:** Customer survey said most receivers recover within a few hours; beyond 24h the event is rarely actionable. Longer retention adds queue depth without value.
- **Impact:** Documented retention policy in `docs/api/webhooks.md`. Older events get DLQ-ed faster, which is what customers actually want.

### 2026-05-08

- **Decision:** Backfill of existing failures will run as a one-shot script gated by a feature flag, not via the normal job queue.
- **Why:** Production has roughly 3M historical failed deliveries. Pushing them through BullMQ would saturate the queue for hours and starve real-time deliveries. A direct script can chunk through the table without touching Redis.
- **Impact:** New file `scripts/backfill_webhook_attempts.ts`. Flag `WEBHOOK_BACKFILL_ENABLED` defaults to false. Documented in `LOGBOOK/notes.md` under Patterns ("Long migrations need feature flags").

## Links

- Branch: `feat-webhook-retries`
- PR: TBD (target: 2026-05-15)
- Related ideas: `LOGBOOK/ideas.md` entry from 2026-04-12
- Related features: `feat-webhook-replay` (planned, draft)
- External: Linear ticket TES-1183, customer thread #c-acme
