class ForecastLocation {
  const ForecastLocation({
    required this.latitude,
    required this.longitude,
    required this.label,
  });

  final double latitude;
  final double longitude;
  final String label;

  factory ForecastLocation.fromJson(Map<String, dynamic> json) =>
      ForecastLocation(
        latitude: json['latitude'].toDouble(),
        longitude: json['longitude'].toDouble(),
        label: json['label'],
      );

  Map<String, dynamic> toJson() => {
    'latitude': latitude,
    'longitude': longitude,
    'label': label,
  };
}

class DailyForecast {
  const DailyForecast({
    required this.date,
    required this.weatherCode,
    required this.high,
    required this.low,
    this.maxWindSpeed,
  });

  final DateTime date;
  final int weatherCode;
  final double high;
  final double low;
  final double? maxWindSpeed;

  String get condition => switch (weatherCode) {
    0 => 'Clear sky',
    1 => 'Mainly clear',
    2 => 'Partly cloudy',
    3 => 'Overcast',
    51 || 53 || 55 => 'Drizzle',
    56 || 57 => 'Freezing drizzle',
    61 || 63 || 65 => 'Rain',
    66 || 67 => 'Freezing rain',
    71 || 73 || 75 || 77 => 'Snow',
    80 || 81 || 82 => 'Rain showers',
    85 || 86 => 'Snow showers',
    95 => 'Thunderstorm',
    _ => 'Unknown conditions',
  };

  factory DailyForecast.fromJson(Map<String, dynamic> json) => DailyForecast(
    date: DateTime.parse(json['date']),
    weatherCode: json['weatherCode'],
    high: json['high'].toDouble(),
    low: json['low'].toDouble(),
    maxWindSpeed: (json['maxWindSpeed'] as num?)?.toDouble(),
  );

  Map<String, dynamic> toJson() => {
    'date': date.toIso8601String().split('T').first,
    'weatherCode': weatherCode,
    'high': high,
    'low': low,
    'maxWindSpeed': maxWindSpeed,
  };
}

class Forecast {
  Forecast({
    required this.location,
    required this.fetchedAt,
    required List<DailyForecast> days,
  }) : days = List.unmodifiable(days);

  final ForecastLocation location;
  final DateTime fetchedAt;
  final List<DailyForecast> days;

  factory Forecast.fromJson(Map<String, dynamic> json) {
    final days = (json['days'] as List)
        .map((day) => DailyForecast.fromJson(day as Map<String, dynamic>))
        .toList();
    if (days.length != 7) throw const FormatException('Incomplete forecast');

    return Forecast(
      location: ForecastLocation.fromJson(
        json['location'] as Map<String, dynamic>,
      ),
      fetchedAt: DateTime.parse(json['fetchedAt'] as String).toUtc(),
      days: days,
    );
  }

  Map<String, dynamic> toJson() => {
    'location': location.toJson(),
    'fetchedAt': fetchedAt.toIso8601String(),
    'days': days.map((day) => day.toJson()).toList(),
  };
}
