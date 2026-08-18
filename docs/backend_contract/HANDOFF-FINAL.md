# WhileAway Flutter Backend Handoff — Frozen API v1

## Contract status

The Flutter-facing route surface is frozen in:

```text
docs/flutter/api-v1-frozen.json
```

Verify before every backend handoff/build:

```bash
php artisan whileaway:api-freeze
```

A failed verification means Flutter integration assumptions may have changed and the backend/frontend teams must review the route diff before release.

## Client rules

- Base URL comes from Flutter build configuration, never hard-coded in widgets.
- API prefix is `/api/v1`.
- Store Bearer session tokens only in OS-backed secure storage.
- Branch on structured `error.code`, not English error messages.
- Send `Accept: application/json` on every request.
- Use `X-Request-Id` when possible for cross-client/server troubleshooting.
- Retry only idempotent operations automatically unless the endpoint/client uses an idempotency key.
- Treat signed media URLs as temporary and refresh them through the API instead of persisting them.
- Never place Supabase service-role, Firebase server credentials, TURN shared secrets or PayHere merchant secrets in Flutter.

## Integration order

1. API client + health + JSON envelope.
2. Register/login/recovery + secure token store.
3. Invite preview/create + partner join.
4. Bootstrap/Home.
5. Profile + space settings + anniversary + absence + streak.
6. Memories + media.
7. Chat + receipts + reactions + attachments.
8. Pings + notifications + FCM registration.
9. Presence/realtime polling or transport adapter.
10. Together Room.
11. Calls/WebRTC using backend-issued ICE configuration.
12. Search/export/account lifecycle.
13. Billing only when intentionally enabled server-side.

## Backend handoff verification

Backend developer runs:

```bash
php artisan whileaway:doctor
php artisan whileaway:full-smoke
php artisan whileaway:auth-smoke
php artisan whileaway:domain-smoke
php artisan whileaway:storage-smoke
php artisan whileaway:api-freeze
```

Flutter developer should consume the frozen manifest rather than scraping routes from source code.

## Breaking-change rule

Do not silently rename/remove/change semantics of an existing `/api/v1` route after Flutter implementation begins. Breaking changes require either:

- a backward-compatible transition inside v1, or
- a new API version with an explicit frontend migration plan.
