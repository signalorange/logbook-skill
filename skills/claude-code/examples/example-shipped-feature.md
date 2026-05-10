<!--
Example: a shipped feature with a complete decisions log and learnings
extracted into notes.md (see example-notes.md).

Project: Tessera. Filename: feat-rate-limit-public-api.md.
-->
---
status: shipped
branch: feat-rate-limit-public-api
---

# Rate limiting on the public API

## Intent

Two enterprise customers triggered an outage by accidentally running a 50-thread import script against `/v1/events`. We need per-IP rate limits on all public routes, with friendly 429 responses and a `Retry-After` header. Goal: cap at 600 req/min per IP, with a sliding window. Out of scope: per-tenant quotas (separate feature).

## Plan

1. ~~Pick a limiter library (compare `@fastify/rate-limit`, `express-rate-limit` adapter, custom Redis script).~~
2. ~~Implement on `/v1/*` routes with a 600/min sliding window.~~
3. ~~Add `Retry-After` and `X-RateLimit-*` headers.~~
4. ~~Add bypass list for known internal IPs (CI, monitoring).~~
5. ~~Load test on staging at 2x the limit.~~
6. ~~Document in customer-facing API docs.~~
7. ~~Roll out behind `RATE_LIMIT_ENABLED` flag, monitor for 48h, then make default-on.~~

## Decisions

### 2026-03-04

- **Decision:** Use `@fastify/rate-limit` with a Redis store, not a custom Lua script.
- **Why:** The library handles sliding-window counting correctly and has been audited. A custom script saves ~15% latency but the cost of correctness bugs is high (false 429s for paying customers). Latency budget allows for the library overhead.
- **Impact:** Adds Redis dependency to the public API path (already there for jobs, so no new infra).

### 2026-03-09

- **Decision:** Limit is per-IP, not per-API-key.
- **Why:** Most abuse comes from misconfigured customer scripts running on a single host. Per-key would let attackers rotate keys; per-IP is harder to circumvent. We accept that customers behind a single egress NAT may share a budget; the 600/min ceiling is generous enough.
- **Impact:** Customers in NAT-heavy environments (universities, large enterprises) may hit limits earlier. Documented in API docs with a "contact us for higher limits" CTA.

### 2026-03-11

- **Decision:** Internal IPs (CI, uptime monitors) bypass the limiter via an allowlist in the config, not a special header.
- **Why:** Headers are spoofable; IP allowlist is simpler and audit-friendly. If we ever expose a "trusted client" header, we should sign it.
- **Impact:** Two new env vars: `RATE_LIMIT_BYPASS_IPS` (CSV) and the allowlist is reloaded only on deploy, not at runtime. Recorded in `notes.md` under Patterns ("Allowlist via config, not headers").

### 2026-03-14

- **Decision:** Discovered during load test that Cloudflare strips `X-Forwarded-For` if the request comes from a Cloudflare-fronted IP. We rely on `CF-Connecting-IP` instead.
- **Why:** Without this, every request appeared to come from Cloudflare's edge IPs and the limiter saw <10 unique IPs total.
- **Impact:** Code change in `src/server/ip.ts`. Added a Gotcha to `notes.md` ("Cloudflare and X-Forwarded-For").

### 2026-03-18

- **Decision:** Shipped on 2026-03-18.
- **Why:** PR #4421 merged after 48h on staging at 2x load with no false 429s. Production canary at 5% for 4h, full rollout at 14:00 UTC.
- **Impact:** Public API now returns 429 for clients exceeding 600 req/min/IP. Two customers hit the limit in the first week (both legitimate bulk imports); we raised their tenant cap. Outage from the original incident is no longer reproducible.

## Links

- Branch: `feat-rate-limit-public-api` (deleted post-merge)
- PR: https://github.com/tessera/tessera/pull/4421
- Related ideas: `LOGBOOK/ideas.md` entry from 2026-02-18
- Related features: `feat-per-tenant-quotas` (draft)
- External: incident report `inc-2026-02-15-acme-outage`
- Shipped: 2026-03-18
