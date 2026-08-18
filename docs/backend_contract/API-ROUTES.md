# WhileAway API v1 — Route Index

Generated from the packaged Laravel router.

`auth:sanctum` = bearer token required. `public/signed` includes public endpoints and temporary signed media URLs.

## System

| Method | Path | Access |
|---|---|---|
| `GET` | `/api/v1/health` | public/signed |
| `GET` | `/api/v1/readiness` | public/signed |

## Auth

| Method | Path | Access |
|---|---|---|
| `POST` | `/api/v1/auth/login` | public/signed |
| `POST` | `/api/v1/auth/logout` | auth:sanctum |
| `POST` | `/api/v1/auth/logout-all` | auth:sanctum |
| `GET` | `/api/v1/auth/me` | auth:sanctum |
| `POST` | `/api/v1/auth/password/change` | auth:sanctum |
| `POST` | `/api/v1/auth/realtime-ticket` | auth:sanctum |
| `POST` | `/api/v1/auth/recovery-code/regenerate` | auth:sanctum |
| `POST` | `/api/v1/auth/recovery/reset` | public/signed |
| `POST` | `/api/v1/auth/register` | public/signed |
| `POST` | `/api/v1/auth/register-with-invite` | public/signed |
| `GET` | `/api/v1/auth/sessions` | auth:sanctum |
| `DELETE` | `/api/v1/auth/sessions/{sessionId}` | auth:sanctum |

## Invites

| Method | Path | Access |
|---|---|---|
| `POST` | `/api/v1/invites` | auth:sanctum |
| `GET` | `/api/v1/invites/{code}` | public/signed |
| `DELETE` | `/api/v1/invites/{inviteId}` | auth:sanctum |

## Profile / Bootstrap

| Method | Path | Access |
|---|---|---|
| `GET` | `/api/v1/bootstrap` | auth:sanctum |
| `GET` | `/api/v1/me` | auth:sanctum |
| `PATCH` | `/api/v1/me/appearance` | auth:sanctum |
| `GET` | `/api/v1/me/bootstrap` | auth:sanctum |
| `PATCH` | `/api/v1/me/profile` | auth:sanctum |

## Space / Relationship

| Method | Path | Access |
|---|---|---|
| `GET` | `/api/v1/space` | auth:sanctum |
| `PATCH` | `/api/v1/space` | auth:sanctum |
| `PUT` | `/api/v1/space/absence` | auth:sanctum |
| `GET` | `/api/v1/space/access` | auth:sanctum |
| `GET` | `/api/v1/space/anniversary` | auth:sanctum |
| `POST` | `/api/v1/space/archive` | auth:sanctum |
| `POST` | `/api/v1/space/checkin` | auth:sanctum |
| `POST` | `/api/v1/space/checkins` | auth:sanctum |
| `POST` | `/api/v1/space/disconnect-partner` | auth:sanctum |
| `GET` | `/api/v1/space/streak` | auth:sanctum |
| `PUT` | `/api/v1/space/theme` | auth:sanctum |
| `POST` | `/api/v1/space/trial/start` | auth:sanctum |
| `GET` | `/api/v1/themes` | auth:sanctum |

## Media

| Method | Path | Access |
|---|---|---|
| `POST` | `/api/v1/media/intents` | auth:sanctum |
| `POST` | `/api/v1/media/upload-intents` | auth:sanctum |
| `DELETE` | `/api/v1/media/{mediaId}` | auth:sanctum |
| `GET` | `/api/v1/media/{mediaId}/access` | auth:sanctum |
| `POST` | `/api/v1/media/{mediaId}/complete` | auth:sanctum |
| `GET` | `/api/v1/media/{mediaId}/content` | public/signed |
| `PUT` | `/api/v1/media/{mediaId}/upload` | public/signed |

## Memories

| Method | Path | Access |
|---|---|---|
| `GET` | `/api/v1/memories` | auth:sanctum |
| `POST` | `/api/v1/memories` | auth:sanctum |
| `GET` | `/api/v1/memories/{id}` | auth:sanctum |
| `PATCH` | `/api/v1/memories/{id}` | auth:sanctum |
| `DELETE` | `/api/v1/memories/{id}` | auth:sanctum |
| `POST` | `/api/v1/memories/{id}/comments` | auth:sanctum |
| `DELETE` | `/api/v1/memories/{id}/comments/{commentId}` | auth:sanctum |
| `PUT` | `/api/v1/memories/{id}/reaction` | auth:sanctum |

## Chat

| Method | Path | Access |
|---|---|---|
| `GET` | `/api/v1/messages` | auth:sanctum |
| `POST` | `/api/v1/messages` | auth:sanctum |
| `POST` | `/api/v1/messages/read` | auth:sanctum |
| `GET` | `/api/v1/messages/search` | auth:sanctum |
| `GET` | `/api/v1/messages/unread-count` | auth:sanctum |
| `DELETE` | `/api/v1/messages/{id}` | auth:sanctum |
| `PUT` | `/api/v1/messages/{id}/reaction` | auth:sanctum |

## Notifications / Push

| Method | Path | Access |
|---|---|---|
| `PUT` | `/api/v1/devices/push-token` | auth:sanctum |
| `DELETE` | `/api/v1/devices/{deviceId}/push-token` | auth:sanctum |
| `GET` | `/api/v1/notification-preferences` | auth:sanctum |
| `PATCH` | `/api/v1/notification-preferences` | auth:sanctum |
| `GET` | `/api/v1/notifications` | auth:sanctum |
| `DELETE` | `/api/v1/notifications/read` | auth:sanctum |
| `POST` | `/api/v1/notifications/read-all` | auth:sanctum |
| `PUT` | `/api/v1/notifications/read-all` | auth:sanctum |
| `GET` | `/api/v1/notifications/unread-count` | auth:sanctum |
| `DELETE` | `/api/v1/notifications/{id}` | auth:sanctum |
| `PUT` | `/api/v1/notifications/{id}/reaction` | auth:sanctum |
| `PATCH` | `/api/v1/notifications/{id}/read` | auth:sanctum |
| `PUT` | `/api/v1/notifications/{id}/read` | auth:sanctum |
| `POST` | `/api/v1/pings` | auth:sanctum |
| `PUT` | `/api/v1/push-devices` | auth:sanctum |
| `DELETE` | `/api/v1/push-devices/{deviceId}` | auth:sanctum |

## Realtime

| Method | Path | Access |
|---|---|---|
| `GET` | `/api/v1/realtime/events` | auth:sanctum |
| `PUT` | `/api/v1/realtime/presence` | auth:sanctum |
| `POST` | `/api/v1/realtime/signal` | auth:sanctum |
| `POST` | `/api/v1/realtime/ticket` | auth:sanctum |

## Together Room

| Method | Path | Access |
|---|---|---|
| `GET` | `/api/v1/together-room` | auth:sanctum |
| `POST` | `/api/v1/together-room/control` | auth:sanctum |
| `PUT` | `/api/v1/together-room/media` | auth:sanctum |
| `POST` | `/api/v1/together/control` | auth:sanctum |
| `GET` | `/api/v1/together/history` | auth:sanctum |
| `PUT` | `/api/v1/together/media` | auth:sanctum |
| `GET` | `/api/v1/together/state` | auth:sanctum |

## Calls

| Method | Path | Access |
|---|---|---|
| `POST` | `/api/v1/calls` | auth:sanctum |
| `GET` | `/api/v1/calls/config` | auth:sanctum |
| `GET` | `/api/v1/calls/pending` | auth:sanctum |
| `GET` | `/api/v1/calls/{id}` | auth:sanctum |
| `POST` | `/api/v1/calls/{id}/answer` | auth:sanctum |
| `POST` | `/api/v1/calls/{id}/end` | auth:sanctum |
| `POST` | `/api/v1/calls/{id}/reject` | auth:sanctum |

## Plans / Billing

| Method | Path | Access |
|---|---|---|
| `POST` | `/api/v1/payments` | auth:sanctum |
| `POST` | `/api/v1/payments/payhere/notify` | public/signed |
| `POST` | `/api/v1/payments/test/complete` | auth:sanctum |
| `GET` | `/api/v1/payments/{id}` | auth:sanctum |
| `GET` | `/api/v1/payments/{id}/status` | auth:sanctum |
| `GET` | `/api/v1/plans` | auth:sanctum |
| `POST` | `/api/v1/webhooks/payhere` | public/signed |

## Exports / Search

| Method | Path | Access |
|---|---|---|
| `GET` | `/api/v1/export/json` | auth:sanctum |
| `GET` | `/api/v1/export/pdf` | auth:sanctum |
| `GET` | `/api/v1/exports/json` | auth:sanctum |
| `GET` | `/api/v1/exports/pdf` | auth:sanctum |
| `GET` | `/api/v1/search` | auth:sanctum |

## Account Lifecycle

| Method | Path | Access |
|---|---|---|
| `GET` | `/api/v1/account/delete-request` | auth:sanctum |
| `POST` | `/api/v1/account/delete-request` | auth:sanctum |
| `DELETE` | `/api/v1/account/delete-request` | auth:sanctum |
| `GET` | `/api/v1/account/deletion` | auth:sanctum |
| `POST` | `/api/v1/account/deletion` | auth:sanctum |
| `DELETE` | `/api/v1/account/deletion` | auth:sanctum |
