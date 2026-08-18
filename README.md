# WhileAway Flutter Frontend v1

Production-oriented Flutter frontend built against the supplied WhileAway Laravel **frozen `/api/v1` contract** and the supplied mobile UI hierarchy.

## What is included

- 93/93 hierarchy screens, sheets, and global/system states registered in `WaRoutes`.
- Five primary destinations only: **Home · Memories · Create · Chat · Us**.
- Warm ivory / blush / deep-burgundy mobile design system matching the supplied UI references.
- Secure session token storage with `flutter_secure_storage`.
- Auth: sign in, create space, join invite, recovery reset/code, app lock.
- Home bootstrap, partner state, streak/check-in, anniversary and latest memory.
- Memories: timeline/gallery, search/filter, composer, drafts, detail, reactions/replies, capsules.
- Private media intent → signed upload → complete pipeline (bearer token is not sent to signed object-storage URLs).
- Chat: messages, reply, reactions, deletion, search, voice UI and attachment flows.
- Pings and notification centre/preferences.
- Together room/provider/load/control/reconnect UI.
- Audio/video call frontend with WebRTC engine hooks and Laravel call/realtime signaling contract.
- Profile, relationship/shared-space, appearance, plans/checkout/payment states.
- Security, devices/sessions, data export and account/space lifecycle flows.
- Generated catalog of all 109 frozen backend API routes.
- Static verification script + Flutter tests + GitHub Actions CI workflow.

## Important build configuration

Do **not** hard-code the server URL. Pass the server origin **without** `/api/v1`:

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.50:8000
```

`AppConfig` appends `/api/v1` automatically.

For an Android emulator, a local host server is commonly reachable through the emulator host bridge. For a physical phone, use the development computer's LAN IP and make sure the Laravel server/firewall is reachable from that phone.

## First-time project/platform setup

This delivery contains the Flutter source and frontend assets. The current build environment used to create this ZIP did not have a Flutter SDK installed, so Android/iOS generated platform folders are intentionally created on the target Flutter machine:

### Windows

```powershell
cd WhileAway-Flutter-Frontend-v1
.\tools\bootstrap-platforms.ps1
```

### macOS/Linux

```bash
cd WhileAway-Flutter-Frontend-v1
./tools/bootstrap-platforms.sh
```

Then read `PLATFORM-SETUP.md` and run:

```bash
flutter analyze
flutter test
flutter run --dart-define=API_BASE_URL=http://YOUR_BACKEND_HOST:8000
```

## Backend assumptions

The frontend uses the supplied frozen contract at:

`docs/backend_contract/api-v1-frozen.json`

Contract route count: **109**  
Contract SHA-256 marker: `ecc306315fe3ba68fe00e6ef6d673d3b40b85a6b90fad44151fca268d07489b8`

Aliases present in the manifest do not need duplicate frontend wrappers; canonical routes are used by `WhileAwayApi`, while all 109 routes remain preserved in `FrozenApiContract`.

## Push notifications

The Laravel backend exposes push-device registration, and the frontend API method is included. The supplied files did **not** include Android/iOS Firebase client configuration. Therefore no Firebase project secrets/config were invented. Add your real `google-services.json` / iOS Firebase configuration before enabling FCM client delivery.

## Destructive-flow note

The hierarchy contains a **Delete Shared Space** UX state, but the supplied frozen backend contract exposes archive and disconnect actions and does not expose a direct delete-space endpoint. The frontend keeps the screen/state but does not invent a destructive API call; it explains the limitation and points to supported lifecycle actions.

## Verification performed in this delivery environment

`python3 tools/static_verify.py` verifies:

- 93 unique hierarchy routes.
- 93/93 route-factory registrations.
- 109/109 generated frozen API route definitions.
- Frozen contract marker/hash.
- All relative Dart imports exist.
- Dart source delimiter integrity.

Actual `flutter analyze`, `flutter test`, device run, Android build and iOS build require a Flutter SDK/platform toolchain and therefore must be run on the Flutter development machine or by the included CI workflow.
