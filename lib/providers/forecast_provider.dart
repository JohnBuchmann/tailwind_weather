import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../models/forecast_state.dart';
import '../repositories/forecast_repository.dart';
import '../services/location_service.dart';

const forecastRefreshInterval = Duration(minutes: 30);

// Providers for dependency injection
final forecastRepositoryProvider = Provider<ForecastRepository>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return ForecastRepository(client);
});

final locationServiceProvider = Provider<LocationService>(
  (ref) => LocationService(),
);

class ForecastNotifier extends AsyncNotifier<ForecastState> {
  @override
  Future<ForecastState> build() async {
    final saved = await ref
        .read(forecastRepositoryProvider)
        .readSavedForecast();
    if (saved == null) return _fetch();

    // Background refresh
    unawaited(
      Future<void>(() async {
        if (ref.mounted) await refresh();
      }),
    );
    return ForecastState(forecast: saved, isCached: true);
  }

  Future<ForecastState> _fetch({bool requestPermission = true}) async {
    final repository = ref.read(forecastRepositoryProvider);
    final location = await ref
        .read(locationServiceProvider)
        .currentLocation(requestPermission: requestPermission);
    final forecast = await repository.fetchForecastFromApi(location);
    await repository.saveForecastToLocalStorage(forecast);
    return ForecastState(forecast: forecast);
  }

  Future<void> refresh({bool onlyIfStale = false}) async {
    final previousState = state.asData?.value;
    if (state.isLoading || previousState?.isRefreshing == true) return;

    if (onlyIfStale && (previousState == null || !_isStale(previousState))) {
      return;
    }

    if (previousState == null) {
      state = const AsyncLoading();
    } else {
      // there is prev state so return it immediately. Fetch fresh data in try/catch below
      state = AsyncData(
        ForecastState(
          forecast: previousState.forecast,
          isRefreshing: true,
          isCached: previousState.isCached,
        ),
      );
    }
    try {
      final newForecastState = await _fetch(requestPermission: !onlyIfStale);
      if (ref.mounted) state = AsyncData(newForecastState);
    } catch (error, stack) {
      if (!ref.mounted) return;

      // on error, revert to previous state if it exists
      if (previousState != null) {
        state = AsyncData(
          ForecastState(
            forecast: previousState.forecast,
            isCached: previousState.isCached,
            warning:
                '${forecastErrorMessage(error)} Showing the last available forecast.',
          ),
        );
      } else {
        state = AsyncError(error, stack);
      }
    }
  }
}

// Is stale if the forecast was fetched more than n minutes ago
bool _isStale(ForecastState forecastState) =>
    DateTime.now().toUtc().difference(forecastState.forecast.fetchedAt) >=
    forecastRefreshInterval;

// Provider to be consumed by the main forecast screen
final forecastProvider = AsyncNotifierProvider<ForecastNotifier, ForecastState>(
  ForecastNotifier.new,
  retry: (_, _) => null,
);

String forecastErrorMessage(Object error) => switch (error) {
  TimeoutException() => 'The request timed out. Check your connection and location signal, then try again.',
  http.ClientException() || FormatException() || Error() => 'Could not load the forecast. Check your connection and location access, then try again.',
  _ => error.toString().replaceFirst('Exception: ', ''),
};
