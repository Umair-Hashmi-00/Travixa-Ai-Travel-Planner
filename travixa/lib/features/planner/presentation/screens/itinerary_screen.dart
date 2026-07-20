import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/state_views.dart';
import '../../domain/entities/trip_plan_entity.dart';
import '../providers/planner_provider.dart';

class ItineraryScreen extends ConsumerWidget {
  const ItineraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final planState = ref.watch(plannerControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Itinerary'),
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark_border_rounded),
            onPressed: () async {
              final saved = await ref.read(plannerControllerProvider.notifier).saveCurrentTrip();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(saved ? 'Trip saved to your history' : 'Unable to save trip')),
                );
              }
            },
          ),
        ],
      ),
      body: planState.when(
        loading: () => const LoadingListView(itemCount: 5, itemHeight: 100),
        error: (err, _) => ErrorStateView(message: err.toString(), onRetry: () {}),
        data: (plan) {
          if (plan == null) {
            return const EmptyStateView(
              title: 'No itinerary yet',
              message: 'Fill in the trip planner form to generate your AI itinerary.',
            );
          }
          return _ItineraryContent(plan: plan);
        },
      ),
    );
  }
}

class _ItineraryContent extends StatelessWidget {
  const _ItineraryContent({required this.plan});

  final TripPlan plan;

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.simpleCurrency(name: 'USD');

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(plan.request.destination, style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 4),
                Text(
                  '${DateFormat('MMM d').format(plan.request.startDate)} — '
                  '${DateFormat('MMM d, yyyy').format(plan.request.endDate)} · '
                  '${plan.request.travelers} traveler${plan.request.travelers > 1 ? 's' : ''}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.savings_outlined, size: 18, color: AppColors.primaryGold),
                    const SizedBox(width: 6),
                    Text(
                      'Estimated total: ${currency.format(plan.budgetBreakdown.total)}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppColors.primaryGold),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text('Budget Breakdown', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        _BudgetBar(plan: plan, currency: currency),
        const SizedBox(height: 28),
        Text('Day-by-Day Plan', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        ...plan.days.map((day) => _DayCard(day: day, currency: currency)),
      ],
    );
  }
}

class _BudgetBar extends StatelessWidget {
  const _BudgetBar({required this.plan, required this.currency});

  final TripPlan plan;
  final NumberFormat currency;

  @override
  Widget build(BuildContext context) {
    final b = plan.budgetBreakdown;
    final rows = [
      ('Hotel', b.hotelCost, Icons.hotel_rounded),
      ('Food', b.foodCost, Icons.restaurant_rounded),
      ('Transport', b.transportCost, Icons.directions_car_filled_rounded),
      ('Activities', b.activitiesCost, Icons.hiking_rounded),
      ('Shopping', b.shoppingCost, Icons.shopping_bag_outlined),
      ('Emergency Buffer', b.emergencyBuffer, Icons.health_and_safety_outlined),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: rows
              .map(
                (r) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      Icon(r.$3, size: 18, color: AppColors.textSecondaryDark),
                      const SizedBox(width: 10),
                      Expanded(child: Text(r.$1)),
                      Text(currency.format(r.$2), style: const TextStyle(fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}

class _DayCard extends StatelessWidget {
  const _DayCard({required this.day, required this.currency});

  final ItineraryDay day;
  final NumberFormat currency;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Card(
        child: ExpansionTile(
          shape: const RoundedRectangleBorder(side: BorderSide.none),
          title: Text('Day ${day.dayNumber} · ${day.title}', style: Theme.of(context).textTheme.titleMedium),
          subtitle: Text(DateFormat('EEEE, MMM d').format(day.date)),
          trailing: Text(currency.format(day.totalCost), style: const TextStyle(color: AppColors.primaryGold)),
          children: day.activities
              .map(
                (a) => ListTile(
                  leading: SizedBox(
                    width: 52,
                    child: Text(a.startTime, style: Theme.of(context).textTheme.bodySmall),
                  ),
                  title: Text(a.title),
                  subtitle: Text('${a.category} · ${a.durationMinutes} min'),
                  trailing: Text(a.estimatedCost == 0 ? 'Free' : currency.format(a.estimatedCost)),
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}
