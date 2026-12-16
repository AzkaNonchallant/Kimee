# LIFETRACK

Flutter client for LIFETRACK, a personal life-management app for tasks, schedules, workouts, and finances. This repository contains the frontend; the Laravel API is maintained separately in the [`Kime`](../Kime) project.

The UI uses the Arctic Blue design system described in [`design.md`](design.md), with API behavior and scope in [`prd.md`](prd.md).

## Features

- Home dashboard with task, workout, schedule, and finance summaries.
- Task management and unified calendar.
- Workout plans, exercises, and sessions.
- Wallets, transactions, and transaction-import review.
- Analytics, profile, settings, and notifications.
- Login and registration with Sanctum token storage.

## Tech stack

- Flutter and Dart
- Riverpod for app state
- Dio for HTTP requests
- Flutter Secure Storage for authentication tokens
- Intl for dates and currency formatting

## Requirements

- Flutter SDK matching the Dart constraint in `pubspec.yaml` (`^3.13.0`).
- A running LIFETRACK Laravel API. See the backend repository for its setup and database configuration.

## Run locally

1. Start the Laravel API. By default, this app expects `http://127.0.0.1:8000/api/v1` on desktop.
2. From this directory, install packages and launch Flutter:

```sh
flutter pub get
flutter run
```

Set another API URL at build/run time with `API_BASE_URL`:

```sh
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000/api/v1
```

Default base URLs:

| Target | API base URL |
|---|---|
| Desktop | `http://127.0.0.1:8000/api/v1` |
| Android emulator | `http://10.0.2.2:8000/api/v1` |

For a physical device, use the development machine's LAN IP and configure the API server and network firewall to accept the device connection. Use HTTPS for deployed environments; do not ship development HTTP URLs.

## Demo account

The backend's `DemoUserSeeder` creates:

- Email: `azka@demo.test`
- Password: `password`

Seed the backend's local database with `php artisan db:seed --class=DemoUserSeeder`. This account and password are for local development only. Do not use them in a deployed environment.

## Checks

```sh
dart format lib test
flutter analyze
flutter test
flutter build linux --debug
```

## Repository layout

```text
lib/
  main.dart
  src/
    core/       API client, theme, and shared widgets
    features/   auth, dashboard, tasks, calendar, workout, finance, analytics, profile
assets/         bundled fonts and app assets
test/           Flutter widget tests
design.md        visual direction
prd.md           product requirements
```

## Notes

- User-facing data comes from the Laravel API; the frontend does not treat local placeholder values as authoritative.
- Authentication tokens are stored using platform secure storage.
- Backend integration, database seeding, and deployment are managed in the separate backend repository.

## License

No license has been specified yet. All rights reserved unless a license is added to this repository.
