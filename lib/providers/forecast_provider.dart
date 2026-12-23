import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../models/forecast_state.dart';
import '../repositories/forecast_repository.dart';
import '../services/location_service.dart';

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
    final forecastRepository = ref.read(forecastRepositoryProvider);

    final saved = await forecastRepository.readSavedForecast();
    if (saved == null) return _fetch();

    // Background refresh
    unawaited(
      Future<void>(() async {
        if (ref.mounted) await refresh();
      }),
    );
    return ForecastState(forecast: saved);
  }

  Future<ForecastState> _fetch() async {
    final forecastRepository = ref.read(forecastRepositoryProvider);

    final location = await ref.read(locationServiceProvider).currentLocation();
    final forecast = await forecastRepository.fetchForecastFromApi(location);
    await forecastRepository.saveForecastToLocalStorage(forecast);
    return ForecastState(forecast: forecast);
  }

  Future<void> refresh() async {
    final previousState = state.asData?.value;
    if (state.isLoading || previousState?.isRefreshing == true) return;

    if (previousState == null) {
      state = const AsyncLoading();
    } else {
      // there is prev state so return it immediately. Fetch fresh data in try/catch below
      state = AsyncData(
        ForecastState(forecast: previousState.forecast, isRefreshing: true),
      );
    }
    try {
      final newForecastState = await _fetch();
      if (ref.mounted) state = AsyncData(newForecastState);
    } catch (error, stack) {
      if (!ref.mounted) return;

      // on error, revert to previous state if it exists
      if (previousState != null) {
        state = AsyncData(
          ForecastState(
            forecast: previousState.forecast,
            warning: '$error Showing the last available forecast.',
          ),
        );
      } else {
        state = AsyncError(error, stack);
      }
    }
  }
}

// Provider to be consumed by the main forecast screen
final forecastProvider = AsyncNotifierProvider<ForecastNotifier, ForecastState>(
  ForecastNotifier.new,
);
