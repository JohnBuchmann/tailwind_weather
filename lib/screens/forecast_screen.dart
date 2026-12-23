import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/forecast_state.dart';
import '../providers/forecast_provider.dart';
import '../widgets/forecast_day_card.dart';
import '../widgets/notice_card.dart';

class ForecastScreen extends ConsumerWidget {
  const ForecastScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncForecast = ref.watch(forecastProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tailwind Weather'),
        actions: [
          IconButton(
            onPressed:
                asyncForecast.isLoading ||
                    asyncForecast.asData?.value.isRefreshing == true
                ? null
                : () => ref.read(forecastProvider.notifier).refresh(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: asyncForecast.when(
          loading: () => const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 20),
                Text('Getting the forecast...'),
              ],
            ),
          ),
          error: (error, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(error.toString(), textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () =>
                        ref.read(forecastProvider.notifier).refresh(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ),
          data: (data) => _buildForecastContent(context, ref, data),
        ),
      ),
    );
  }

  Widget _buildForecastContent(
    BuildContext context,
    WidgetRef ref,
    ForecastState data,
  ) {
    final forecast = data.forecast;
    final textTheme = Theme.of(context).textTheme;

    return RefreshIndicator(
      onRefresh: () => ref.read(forecastProvider.notifier).refresh(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text(
            forecast.location.label,
            style: textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          if (kIsWeb) ...[
            const Text(
              '(City and region names are available in the mobile app. Web displays coordinates.)',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 20),

          if (data.isRefreshing) ...[
            const LinearProgressIndicator(),
            const SizedBox(height: 8),
            const Text('Updating for your current location…'),
            const SizedBox(height: 16),
          ],
          if (data.warning case final warning?) ...[
            NoticeCard(message: warning),
            const SizedBox(height: 12),
          ],
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('7-day forecast', style: textTheme.titleMedium),
              const Text('High / Low · °F'),
            ],
          ),
          const SizedBox(height: 12),
          for (final day in forecast.days) ForecastDayCard(day: day),
        ],
      ),
    );
  }
}
