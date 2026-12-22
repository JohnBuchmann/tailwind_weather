import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/forecast.dart';

class ForecastDayCard extends StatelessWidget {
  const ForecastDayCard({super.key, required this.day});

  final DailyForecast day;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              _conditionIcon(day.weatherCode),
              size: 30,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DateFormat('EEE, MMM d').format(day.date),
                    style: textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(day.condition, style: textTheme.bodySmall),
                  const SizedBox(height: 4),
                  Text(
                    day.maxWindSpeed == null
                        ? 'Max tailwind: —'
                        : 'Max tailwind: ${day.maxWindSpeed!.round()} mph',
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('${day.high.round()}°', style: textTheme.titleLarge),
                Text('${day.low.round()}°', style: textTheme.bodyLarge),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

IconData _conditionIcon(int code) => switch (code) {
  0 || 1 => Icons.wb_sunny_outlined,
  2 => Icons.wb_cloudy_outlined,
  3 => Icons.cloud_outlined,
  45 || 48 => Icons.foggy,
  51 ||
  53 ||
  55 ||
  56 ||
  57 ||
  61 ||
  63 ||
  65 ||
  66 ||
  67 ||
  80 ||
  81 ||
  82 => Icons.water_drop_outlined,
  71 || 73 || 75 || 77 || 85 || 86 => Icons.ac_unit,
  95 || 96 || 99 => Icons.thunderstorm_outlined,
  _ => Icons.help_outline,
};
