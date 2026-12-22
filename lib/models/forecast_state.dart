import 'forecast.dart';

class ForecastState {
  const ForecastState({
    required this.forecast,
    this.isRefreshing = false,
    this.isCached = false,
    this.warning,
  });

  final Forecast forecast;
  final bool isRefreshing;
  final bool isCached;
  final String? warning;
}
