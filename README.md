# LIFETRACK Flutter

Flutter frontend for the LIFETRACK Laravel API. The UI follows the Arctic Blue design direction in `design.md`; API contracts and feature scope are documented in `prd.md`.

## Run locally

1. Start the Laravel API in `../Kime` at `http://127.0.0.1:8000`.
2. Fetch Flutter packages with `flutter pub get`.
3. Run the app with `flutter run`.

The default API base is `http://127.0.0.1:8000/api/v1` on desktop and `http://10.0.2.2:8000/api/v1` on Android emulators. Override it with:

```sh
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000/api/v1
```

For a physical device, use the development machine's LAN IP and configure the Laravel server to accept connections from the device. Do not ship HTTP API URLs for production.

## Verify

```sh
flutter analyze
flutter test
flutter build linux --debug
```

The app stores the Sanctum token using platform secure storage. Demo account access requires credentials created in the local Laravel database; do not place a long-lived bearer token in source code.
