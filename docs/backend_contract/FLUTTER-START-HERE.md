# Flutter Developer — Start Here

Use the backend API under `/api/v1`.

Read in this order:

1. `docs/flutter/HANDOFF-FINAL.md`
2. `docs/flutter/api-v1-frozen.json`
3. `docs/FLUTTER-HANDOFF.md`
4. `docs/WhileAway-API.postman_collection.json`
5. `docs/api-routes-v1.json`

For authenticated calls send the Sanctum token returned by register/login:

```text
Authorization: Bearer <token>
Accept: application/json
```

The recovery code returned at account creation/reset is sensitive and must be shown intentionally to the user; never log it in Flutter analytics/crash logs.

Private media must use the backend media flow. Do not make Supabase storage buckets public and do not embed a service-role key in the mobile application.

Realtime, Together Room and call signaling should use the backend API/event contract rather than accessing database rows directly from Flutter.
