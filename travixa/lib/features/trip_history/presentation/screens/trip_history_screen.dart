import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../planner/domain/entities/trip_plan_entity.dart';
import '../../../planner/presentation/providers/planner_provider.dart';

/// "Trips" tab: saved trips, pull-to-refresh, delete, duplicate-to-planner.
class TripHistoryScreen extends ConsumerWidget {
  const TripHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tripsAsync = ref.watch(savedTripsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My Trips')),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(savedTripsProvider),
        child: tripsAsync.when(
          loading: () => const LoadingListView(),
          error: (err, _) => ErrorStateView(message: err.toString(), onRetry: () => ref.invalidate(savedTripsProvider)),
          data: (trips) {
            if (trips.isEmpty) {
              return EmptyStateView(
                title: 'No saved trips yet',
                message: 'Generate a plan with the AI Trip Planner and save it here.',
                icon: Icons.card_travel_outlined,
                actionLabel: 'Plan a Trip',
                onAction: () => context.push('/planner'),
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: trips.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, i) => _TripTile(trip: trips[i], ref: ref),
            );
          },
        ),
      ),
    );
  }
}

class _TripTile extends StatelessWidget {
  const _TripTile({required this.trip, required this.ref});

  final TripPlan trip;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.simpleCurrency(name: 'USD');
    return Dismissible(
      key: ValueKey(trip.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(color: AppColors.error, borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
      ),
      onDismissed: (_) async {
        await ref.read(plannerRepositoryProvider).deleteTrip(trip.id);
        ref.invalidate(savedTripsProvider);
      },
      child: Card(
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: const CircleAvatar(
            backgroundColor: AppColors.cardTeal,
            child: Icon(Icons.map_outlined, color: AppColors.primaryGold),
          ),
          title: Text(trip.request.destination, style: Theme.of(context).textTheme.titleMedium),
          subtitle: Text(
            '${DateFormat('MMM d').format(trip.request.startDate)} — '
            '${DateFormat('MMM d, yyyy').format(trip.request.endDate)}',
          ),
          trailing: Text(currency.format(trip.budgetBreakdown.total)),
        ),
      ),
    );
  }
}
