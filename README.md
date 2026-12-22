# Tailwind Weather

A small Android app showing seven days of weather for the device's location, with the most recently fetched forecast saved for offline use.

## Build and run

Requires Flutter with Dart 3.13.7 or a compatible newer stable SDK, plus the Android SDK.

Connect an Android phone with USB debugging enabled, or start an Android emulator.

```sh
flutter pub get
flutter devices
flutter run -d <android-device-id>
```

Build a debug APK:

```sh
flutter build apk --debug
```

## Libraries and structure

- **Flutter**: UI and platform integration.
- **flutter_riverpod**: Global state management.
- **http**: for http requests (Open-Meteo API).
- **shared_preferences**: `SharedPreferencesAsync` for persisting data to local storage.
- **geolocator / geocoding**: foreground location, permissions, and city/region lookup.
- **intl**: date/time formatting.

`ForecastRepository` handles HTTP, JSON parsing, and persistence. `LocationService` handles device location. `ForecastNotifier` coordinates loading and refresh state; the screen displays that state.

Models live in `lib/models`.

Typography uses Flutter's built-in text theme, with no custom styles file.

## Cache and refresh policy

- Show the saved forecast immediately on launch, then refresh using the current device location.
- Pull-to-refresh or the toolbar button always fetches again.
- On resume (bringing app to foreground), refresh if the last successful fetch was at least 30 minutes ago.
- After a successful fetch, update the forecast and save/persist its location, timestamp, and daily entries.
- If refreshing fails, retain the previous forecast and location with a warning.

## Tradeoffs and assumptions

- Fahrenheit only, with no unit selector or location search.
- The 30-minute threshold is an app policy. No periodic timers.
- Errors use ordinary exceptions with readable messages and a Retry button.
- Automated tests were excluded for the short exercise. With more time: add repository/notifier/widget tests, locale-based units, accessibility checks, and Android release validation.
