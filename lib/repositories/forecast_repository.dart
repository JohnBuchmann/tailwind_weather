import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/forecast.dart';

class ForecastRepository {
  ForecastRepository(this._httpClient);

  final http.Client _httpClient;
  final _localStorage = SharedPreferencesAsync();
  static const _cacheKey = 'latest_forecast';

  Future<Forecast?> readSavedForecast() async {
    try {
      final saved = await _localStorage.getString(_cacheKey);
      return saved == null
          ? null
          : Forecast.fromJson(jsonDecode(saved) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<Forecast> fetchForecastFromApi(ForecastLocation location) async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': '${location.latitude}',
      'longitude': '${location.longitude}',
      'daily': 'weather_code,temperature_2m_max,temperature_2m_min,wind_speed_10m_max',
      'timezone': 'auto',
      'forecast_days': '7',
      'temperature_unit': 'fahrenheit',
      'wind_speed_unit': 'mph',
    });
    final response = await _httpClient
        .get(uri)
        .timeout(
          const Duration(seconds: 15),
          onTimeout: () => throw Exception(
            'The weather service took too long to respond. Try again.',
          ),
        );
    if (response.statusCode != 200) {
      throw Exception('The weather service is unavailable. Please try again.');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final daily = json['daily'] as Map<String, dynamic>;

    final dates = daily['time'] as List;
    final codes = daily['weather_code'] as List;
    final highs = daily['temperature_2m_max'] as List;
    final lows = daily['temperature_2m_min'] as List;
    final windSpeeds = daily['wind_speed_10m_max'] as List;

    return Forecast(
      location: location,
      fetchedAt: DateTime.now().toUtc(),
      days: List.generate(
        7,
        (i) => DailyForecast(
          date: DateTime.parse(dates[i] as String),
          weatherCode: codes[i] as int,
          high: (highs[i] as num).toDouble(),
          low: (lows[i] as num).toDouble(),
          maxWindSpeed: (windSpeeds[i] as num?)?.toDouble(),
        ),
      ),
    );
  }

  Future<void> saveForecastToLocalStorage(Forecast forecast) async {
    try {
      await _localStorage.setString(_cacheKey, jsonEncode(forecast.toJson()));
    } on Exception {
      return;
    }
  }
}
