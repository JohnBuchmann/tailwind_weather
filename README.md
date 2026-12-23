# Tailwind Weather

Simple 7-day weather app.

## Try it without installing anything

A hosted web build is available for convenience at [tailwindweather.netlify.app](https://tailwindweather.netlify.app/).

For the full mobile experience, install Flutter and run the Android app as described below.

## Install Flutter

Install the Flutter SDK by following the official guide for your platform:
https://docs.flutter.dev/get-started/install

After installation, run `flutter doctor` and resolve any issues it reports. For Android development you'll also need Android Studio (or the standalone Android SDK) with an emulator or a physical device enabled for USB debugging.

## Clone the repo

```sh
git clone https://github.com/JohnBuchmann/tailwind_weather.git
cd tailwind_weather
```

## Build and run

Requires Flutter with Dart 3.13.7 or a compatible newer stable SDK, plus the Android SDK.

Connect an Android phone with USB debugging enabled, or start an Android emulator.

```sh
flutter pub get
flutter devices
flutter run -d <android-device-id>
```

## Libraries and structure

- **Flutter**: UI framework. What I'm most comfortable with. Good styling defaults and most batteries included. Great for rapid development.
- **flutter_riverpod**: Global state management.
- **shared_preferences**: `SharedPreferencesAsync` for persisting data to local storage.
- **geolocator / geocoding**: foreground location, permissions, and city/region lookup.

```
lib/
├── models/              # Data models (Forecast, DailyForecast, Location)
├── services/            # Business logic (LocationService)
├── repositories/        # Data access layer (ForecastRepository)
├── providers/           # Riverpod providers (state management)
├── widgets/             # Reusable UI components
├── screens/             # Screen widgets
└── main.dart            # App entry point
```

## Architectural decisions

- **State Management**: Used Riverpod for state management and separation of concerns. UI reads one source of truth for data (UI doesn't care if data is from api or from local storage)
- **Data Layer**: Separated data access into `ForecastRepository` for HTTP and persistence, and `LocationService` for device location.
- **UI Layer**: Used reusable widgets and screen widgets.

## Tradeoffs and assumptions

- Fahrenheit only, with no unit selector or location search.
- Refresh happens on launch or manually, not automatically when returning to the app.
- Automated tests were excluded for the short exercise.

## With additional time

- If current-location lookup times out, fetch fresh weather using coordinates from the SAVED forecast when available, with an explicit “Using your last saved location” notice.
- More fine-grained error messages for different failure types (permission, network, parsing).
- Display a city/region name on web instead of only coordinates. The `geocoding` plugin only supports Android/iOS, so this would need a different approach on web.
- Add freshness checks and automatic refresh when returning to the app.
- Support switching between Fahrenheit and Celsius, mph/kmh for wind.
- Split the repository's API and storage responsibilities into separate classes if the app grows; at this size, keeping them together is intentional.
- Weather "day" cards could be expanded to show more details.
