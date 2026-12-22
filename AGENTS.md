# Project conventions

- This take-home targets Android and iOS. Desktop/web platform folders are generated scaffolding, not supported targets.
- Use handwritten Riverpod providers and AsyncNotifier; do not introduce generators, StateNotifier, or ChangeNotifier.
- Models/enums belong in lib/models. Use Flutter's built-in text theme; do not add a custom text-styles file for this exercise.
- Keep the architecture small: one forecast repository for HTTP/cache, one location service, and one forecast notifier.
- Automated tests are intentionally excluded from this exercise's scope. Do not add test infrastructure unless requested.

# Verification

- Format: `dart format lib`
- Check formatting: `dart format --output=none --set-exit-if-changed lib`
- Analyze: `flutter analyze`
- Android debug build: `flutter build apk --debug`
- Devices/run: `flutter devices`, then `flutter run -d <device-id>`
- iOS SPM: prefix build/run commands with `BYPASS_PERMISSION_LOCATION_ALWAYS=1` to exclude unused always-location authorization from geolocator_apple.
- Manually verify location allow/deny, pull-to-refresh, saved forecast after offline restart, and stale refresh on resume.
