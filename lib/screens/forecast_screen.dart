import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/forecast_state.dart';
import '../providers/forecast_provider.dart';
import '../widgets/forecast_day_card.dart';
import '../widgets/notice_card.dart';

class ForecastScreen extends ConsumerStatefulWidget {
  const ForecastScreen({super.key});

  @override
  ConsumerState<ForecastScreen> createState() => _ForecastScreenState();
}

class _ForecastScreenState extends ConsumerState<ForecastScreen> {
  late final AppLifecycleListener
  _lifecycle; // used to refresh the forecast when the app resumes

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        ref.read(forecastProvider.notifier).refresh(onlyIfStale: true);
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
                Text('Finding your local forecast…'),
              ],
            ),
          ),
          error: (error, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    forecastErrorMessage(error),
                    textAlign: TextAlign.center,
                  ),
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
          data: (data) => _buildForecastContent(data),
        ),
      ),
    );
  }

  Widget _buildForecastContent(ForecastState data) {
    final forecast = data.forecast;
    final textTheme = Theme.of(context).textTheme;
    return RefreshIndicator(
      onRefresh: () => ref.read(forecastProvider.notifier).refresh(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          const Icon(Icons.location_on_outlined, size: 28),
          const SizedBox(height: 8),
          Text(
            forecast.location.label,
            style: textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          if (kIsWeb) ...[
            Text(
              '(City and region names are available in the mobile app. Web displays coordinates.)',
              style: textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 20),

          if (data.isRefreshing) ...[
            const LinearProgressIndicator(),
            const SizedBox(height: 8),
            Text(
              'Updating for your current location…',
              style: textTheme.bodySmall,
            ),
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
              Text('High / Low · °F', style: textTheme.bodySmall),
            ],
          ),
          const SizedBox(height: 12),
          for (final day in forecast.days) ForecastDayCard(day: day),
        ],
      ),
    );
  }
}
