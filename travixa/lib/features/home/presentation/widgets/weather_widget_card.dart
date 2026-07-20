import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/state_views.dart';
import '../providers/home_provider.dart';

/// Compact current-weather card for the home screen. Silently collapses
/// to a friendly prompt if location/weather isn't available yet, rather
/// than showing a raw error — weather is a nice-to-have here, not a
/// blocking flow.
class WeatherWidgetCard extends ConsumerWidget {
  const WeatherWidgetCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weatherAsync = ref.watch(homeWeatherProvider);

    return weatherAsync.when(
      loading: () => const SizedBox(
        height: 96,
        child: LoadingListView(itemCount: 1, itemHeight: 96),
      ),
      error: (_, __) => _fallback(context),
      data: (result) => result.when(
        success: (weather) => Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: AppColors.heroGradient,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Icon(_iconFor(weather.condition), size: 44, color: AppColors.primaryGold),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(weather.cityName, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white)),
                    Text(weather.condition, style: Theme.of(context).textTheme.bodySmall),
                    if (weather.hasRainAlert)
                      const Padding(
                        padding: EdgeInsets.only(top: 4),
                        child: Text('☔ Rain expected — indoor plans recommended',
                            style: TextStyle(color: AppColors.info, fontSize: 12)),
                      ),
                  ],
                ),
              ),
              Text(
                '${weather.temperatureCelsius.round()}°C',
                style: Theme.of(context).textTheme.displayMedium?.copyWith(color: Colors.white),
              ),
            ],
          ),
        ),
        failure: (_) => _fallback(context),
      ),
    );
  }

  Widget _fallback(BuildContext context) => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderTeal),
        ),
        child: Row(
          children: [
            const Icon(Icons.location_off_outlined, color: AppColors.textSecondaryDark),
            const SizedBox(width: 12),
            Expanded(
              child: Text('Enable location for local weather', style: Theme.of(context).textTheme.bodyMedium),
            ),
          ],
        ),
      );

  IconData _iconFor(String condition) {
    switch (condition.toLowerCase()) {
      case 'rain':
      case 'drizzle':
        return Icons.water_drop_rounded;
      case 'thunderstorm':
        return Icons.thunderstorm_rounded;
      case 'snow':
        return Icons.ac_unit_rounded;
      case 'clouds':
        return Icons.cloud_rounded;
      default:
        return Icons.wb_sunny_rounded;
    }
  }
}
