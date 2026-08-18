# WhileAway Flutter Frontend — Implementation Summary

## Navigation contract

The public mobile surface is intentionally limited to five destinations:

1. Home
2. Memories
3. Create
4. Chat
5. Us

All advanced features are secondary flows from those destinations.

## Architecture

```text
Tap / UI intent
  -> Screen state / AppController
  -> WhileAwayApi repository
  -> ApiClient
  -> Laravel /api/v1 business rule
  -> structured success/error
  -> deterministic UI response
```

### Key folders

- `lib/app/` — route inventory and route factory.
- `lib/core/` — API configuration, HTTP client, secure storage, theme and JSON helpers.
- `lib/data/` — frozen endpoint catalog and API repository.
- `lib/services/` — private-media upload and WebRTC call engine.
- `lib/state/` — session/bootstrap/app-lock/realtime controller.
- `lib/ui/` — auth, main tabs, feature flows, settings and system states.
- `test/` — contract/route/helper tests.
- `tools/` — source verifier and platform bootstrap scripts.

## UI design language

Implemented from the supplied UI ZIP references:

- warm ivory/blush background
- deep burgundy primary actions
- soft rose/burgundy accents
- large rounded cards and sheets
- calm, low-clutter mobile layout
- heart/relationship line iconography
- gentle status pills and clear destructive red states

## Backend integration

- The build-time server origin is set with `API_BASE_URL`.
- `ApiClient` appends `/api/v1` and sends bearer authentication only to the API server.
- Structured backend `error.code` / `error.message` is converted to safe `ApiException` UI messages.
- A confirmed 401 clears the secure token; network loss does not sign the user out.
- Media uses backend upload intents and signed object-storage URLs.
- Realtime durable events are polled from the backend contract; presence/signaling hooks are included.
- Calls use backend call lifecycle endpoints and WebRTC media hooks.

## Known external configuration

Project-specific Firebase client files were not supplied, so FCM client initialization is intentionally not fabricated.
