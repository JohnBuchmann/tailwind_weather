# Tailwind Weather

A small Android/iOS app showing seven days of weather for the device's location, with the most recently fetched forecast saved for offline use.

## Build and run

Requires Flutter with Dart 3.13.7 or a compatible newer stable SDK, plus the Android SDK or Xcode.

```sh
flutter pub get
flutter devices
flutter run -d <device-id>
```

Allow location access when prompted; approximate location is sufficient.

```sh
flutter build apk --debug
BYPASS_PERMISSION_LOCATION_ALWAYS=1 flutter build ios --no-codesign
```

For iOS, configure a development team in Xcode if signing is not set up. With the generated Swift Package Manager setup, also prefix iOS run commands with `BYPASS_PERMISSION_LOCATION_ALWAYS=1` to exclude the location plugin's unused always-location authorization path. Android debug builds have been verified; iOS and phone runtime checks remain unverified. Desktop/web are outside the exercise's scope.

## Libraries and structure

- **flutter_riverpod**: handwritten dependency providers and `AsyncNotifier`; no generators.
- **http**: requests to [Open-Meteo](https://api.open-meteo.com/v1/forecast); no API key needed.
- **shared_preferences**: `SharedPreferencesAsync` stores one forecast as JSON.
- **geolocator / geocoding**: foreground location, permissions, and best-effort city/region lookup with coordinates fallback.
- **intl**: date/time formatting.

`ForecastRepository` handles HTTP, JSON parsing, and persistence. `LocationService` handles device location. `ForecastNotifier` coordinates loading and refresh state; the screen displays that state. Models live in `lib/models`. Typography uses Flutter's built-in text theme, with no custom styles file. No interfaces, generators, database, or separate API/cache layers are needed for this scope.

## Cache and refresh policy

- Show the saved forecast immediately on launch, then refresh using the current device location.
- Pull-to-refresh or the toolbar button always fetches again.
- On resume, refresh if the last successful fetch was at least 30 minutes ago.
- After a successful fetch, update the forecast and save its location, timestamp, and daily entries.
- If refreshing fails, retain the previous forecast and location with a warning. Cache-write failures are ignored without a separate warning, so fresh weather remains visible; an unreadable cache is also ignored.

The last-updated timestamp and actual forecast dates remain visible. An old offline forecast may not cover seven future days; it is never relabeled as today's data.

## Tradeoffs and assumptions

- Fahrenheit only, with no unit selector or location search. Cache versioning and unit metadata are intentionally omitted.
- `timezone=auto` aligns API dates with the requested location. Dates are displayed as returned; timezone metadata and timezone-based expiry checks are omitted.
- The 30-minute threshold is an app policy. No periodic timers or background location tracking.
- Errors use ordinary exceptions with readable messages and a Retry button. If location is disabled or permanently denied, users enable it manually in device Settings; there is no in-app Settings navigation.
- Keep a basic seven-day response check; detailed temperature/date validation and per-format parsing error messages are omitted. Invalid responses still reach the normal error/fallback UI.
- Preferences hold a small, replaceable cache, not critical data. The app does not log coordinates.
- Automated tests were excluded for the short exercise. With more time: add repository/notifier/widget tests, locale-based units, accessibility checks, and iOS/release validation.

## Verification

```sh
dart format --output=none --set-exit-if-changed lib
flutter analyze
flutter build apk --debug
```

Before submission, manually check location allow/deny, seven daily forecasts, pull-to-refresh, offline restart after a successful fetch, and stale refresh on resume. Device/offline behavior has not yet been manually verified.
