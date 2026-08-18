# WhileAway Platform Setup

The frontend source is platform-neutral. Run `tools/bootstrap-platforms.ps1` (Windows) or `tools/bootstrap-platforms.sh` (macOS/Linux) once to generate the Android/iOS folders using the Flutter SDK installed on your development machine.

## Android permissions

After platform generation, make sure `android/app/src/main/AndroidManifest.xml` contains permissions required by enabled features:

```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.RECORD_AUDIO" />
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
```

Photo/media access depends on the Android SDK level and `image_picker`/system picker behavior. Follow the package-generated/platform guidance rather than requesting broader storage access than needed.

For development against an `http://` LAN backend, Android may require cleartext development traffic to be enabled. Prefer HTTPS for production.

## iOS usage descriptions

Add clear app-specific usage descriptions to `ios/Runner/Info.plist` for features you enable, including camera, microphone and photo library. The text should explain that WhileAway uses them for profile photos, memory/chat media and calls.

## Biometrics

`local_auth` is used for the optional global app lock. Complete the package's Android/iOS platform setup after generating platform folders.

## WebRTC

`flutter_webrtc` is included for audio/video call media. The actual ICE server list is requested from the Laravel `/api/v1/calls/config` contract rather than hard-coded in the app.

## Firebase / FCM

Push registration is present in `WhileAwayApi.registerPushDevice()`, but Firebase client config was not supplied in the source package. Add the real Firebase files and client initialization only when those project-specific files are available.

## API base URL

Pass only the server origin:

```bash
flutter run --dart-define=API_BASE_URL=https://api.example.com
```

The app automatically calls `https://api.example.com/api/v1/...`.
