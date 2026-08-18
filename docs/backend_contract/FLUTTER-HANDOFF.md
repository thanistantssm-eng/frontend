# WhileAway Flutter Backend Handoff

Backend API version: `v1`

## Base URL

Flutter must receive the API host from build configuration, for example `--dart-define=API_BASE_URL=...`; do not hard-code production URLs in widgets.

All application endpoints are under:

```text
/API HOST/api/v1
```

Use the developer machine LAN address for a physical test phone. Emulator loopback addresses differ by platform, so keep the base URL configurable.

## Standard headers

Authenticated routes:

```http
Accept: application/json
Content-Type: application/json
Authorization: Bearer <session token>
X-Request-Id: <optional client request id>
```

Store the session token using OS-backed secure credential storage. Do not put it in ordinary preferences, logs or analytics.

## Response envelope

Success:

```json
{
  "data": {},
  "meta": { "requestId": "req_..." }
}
```

Error:

```json
{
  "error": {
    "code": "SOME_CODE",
    "message": "Human readable message",
    "details": null,
    "requestId": "req_..."
  }
}
```

Flutter should branch on `error.code`, not English message text.

## Recommended integration order

1. Health + API client + secure token store.
2. Register/login/recovery.
3. Owner invite and partner join.
4. Bootstrap and Home.
5. Profile, relationship settings, anniversary, absence/check-ins.
6. Memories + media.
7. Chat + media/read receipts/reactions.
8. Pings, notifications and FCM device registration.
9. Realtime polling/presence.
10. Together Room.
11. Calls + WebRTC signaling + dynamic ICE config.
12. Billing only after PayHere is deliberately enabled.
13. Export and account lifecycle.

## Authentication

Public core routes:

```text
POST /api/v1/auth/register
POST /api/v1/auth/register-with-invite
POST /api/v1/auth/login
POST /api/v1/auth/recovery/reset
GET  /api/v1/invites/{code}
```

After register/login, read `data.session.token`. Add it as Bearer token to protected requests.

Session management:

```text
GET    /api/v1/auth/sessions
DELETE /api/v1/auth/sessions/{sessionId}
POST   /api/v1/auth/logout
POST   /api/v1/auth/logout-all
POST   /api/v1/auth/password/change
POST   /api/v1/auth/recovery-code/regenerate
```

Show a newly generated recovery code once and strongly prompt the user to save it securely. Recovery resets password, rotates the recovery code and revokes all sessions.

## App navigation to API groups

### Home

Start with:

```text
GET /api/v1/bootstrap
GET /api/v1/space
GET /api/v1/space/anniversary
GET /api/v1/space/streak
GET /api/v1/notifications/unread-count
GET /api/v1/messages/unread-count
```

### Memories

```text
GET    /api/v1/memories
POST   /api/v1/memories
GET    /api/v1/memories/{id}
PATCH  /api/v1/memories/{id}
DELETE /api/v1/memories/{id}
POST   /api/v1/memories/{id}/comments
DELETE /api/v1/memories/{id}/comments/{commentId}
PUT    /api/v1/memories/{id}/reaction
```

The backend preserves memory types, mood/category values, ownership rules and locked capsule behavior.

### Create

Create uses the Memories endpoints plus the media flow below. Do not upload raw media as Base64 JSON.

### Chat

```text
GET    /api/v1/messages
POST   /api/v1/messages
DELETE /api/v1/messages/{id}
PUT    /api/v1/messages/{id}/reaction
POST   /api/v1/messages/read
GET    /api/v1/messages/search
GET    /api/v1/messages/unread-count
```

### Us

Use profile/space/theme/check-in/Together/calls/plans/export/account routes. The machine-readable complete list is `docs/flutter/api-manifest.json`.

## Private media flow

Request intent:

```http
POST /api/v1/media/intents
```

Example body:

```json
{
  "purpose": "memory",
  "fileName": "photo.jpg",
  "mimeType": "image/jpeg",
  "byteSize": 123456
}
```

If `data.upload.transport` is `supabase-signed`:

1. `PUT` the raw bytes to `data.upload.url`.
2. Use exactly the returned upload headers.
3. Do not send the Laravel Bearer token to the Supabase signed upload URL.
4. Call `POST /api/v1/media/{id}/complete`.

If transport is `laravel-signed`, `PUT` raw bytes to the returned Laravel signed URL instead.

For display/playback, call `GET /api/v1/media/{id}/access` and use the short-lived URL returned by the API. Refresh it when expired; never persist it as the permanent media address.

## Push notifications

After obtaining an FCM token:

```http
PUT /api/v1/devices/push-token
```

Send `deviceId`, `platform`, token and optional label/app version/locale. Push is supplementary; the Notifications tab remains the durable source of notification state.

## Realtime

The production-safe backend includes durable event polling and presence even if a dedicated WebSocket transport is not deployed:

```text
POST /api/v1/realtime/ticket
PUT  /api/v1/realtime/presence
GET  /api/v1/realtime/events?after=<cursor>
```

Flutter should keep a monotonically advancing event cursor, deduplicate by event ID and refresh authoritative state when reconnecting.

## Together Room

```text
GET  /api/v1/together/state
GET  /api/v1/together/history
PUT  /api/v1/together/media
POST /api/v1/together/control
```

Treat server state/version as authoritative. Do not let each phone independently decide the final playback state after concurrent controls.

## Calls

Before creating a WebRTC peer connection:

```text
GET /api/v1/calls/config
```

Use the returned `iceServers` directly for `RTCPeerConnection`. TURN credentials are temporary and must not be cached permanently.

Call state/signaling:

```text
GET  /api/v1/calls/pending
POST /api/v1/calls
GET  /api/v1/calls/{id}
POST /api/v1/calls/{id}/answer
POST /api/v1/calls/{id}/reject
POST /api/v1/calls/{id}/end
POST /api/v1/realtime/signal
```

The backend enforces the ring timeout and plan call duration. Flutter still owns microphone/camera permissions and the actual WebRTC media peer connection.

## Billing

Keep billing UI hidden or disabled while `data.payment.enabled` is false. When enabled, create the payment through the API and trust subscription activation only after backend webhook verification.

## Important HTTP/error handling

- `401`: token missing/expired/revoked -> clear local auth and return to login.
- `402`: feature requires a plan -> show access/paywall state from backend.
- `403`: authenticated but action not permitted.
- `404`: resource no longer exists / invite invalid.
- `409`: state conflict (for example full space or stale operation).
- `422`: validation error; map `error.details` to form fields.
- `429`: respect cooldown/retry timing; do not auto-spam retries.
- `500/503`: keep local draft where relevant and offer retry.

## Generated API manifest

`docs/flutter/api-manifest.json` contains all current `/api/v1` routes, HTTP methods, auth requirement and middleware. It is generated from Laravel's route registry and should be treated as the route-surface handoff artifact.

## Frozen API contract

The stable Flutter-facing route manifest is `docs/flutter/api-v1-frozen.json`.

Before backend/frontend handoff or release:

```bash
php artisan whileaway:api-freeze
```

See `docs/flutter/HANDOFF-FINAL.md` for the frozen-contract rules and frontend integration order.
