import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/di/service_locator.dart';
import '../../domain/entities/trip_plan_entity.dart';
import '../../domain/repositories/planner_repository.dart';

final plannerRepositoryProvider = Provider<PlannerRepository>((ref) => sl<PlannerRepository>());

/// Generates and holds the current AI-planned trip so the itinerary
/// screen can be pushed with no arguments and just watch this provider.
class PlannerController extends StateNotifier<AsyncValue<TripPlan?>> {
  PlannerController(this._repository) : super(const AsyncValue.data(null));

  final PlannerRepository _repository;

  Future<void> generate(TripRequest request) async {
    state = const AsyncValue.loading();
    final result = await _repository.generateItinerary(request);
    state = result.when(
      success: (plan) => AsyncValue.data(plan),
      failure: (f) => AsyncValue.error(f.message, StackTrace.current),
    );
  }

  Future<bool> saveCurrentTrip() async {
    final plan = state.valueOrNull;
    if (plan == null) return false;
    final result = await _repository.saveTrip(plan);
    return result.isSuccess;
  }
}

final plannerControllerProvider = StateNotifierProvider<PlannerController, AsyncValue<TripPlan?>>((ref) {
  return PlannerController(ref.watch(plannerRepositoryProvider));
});

/// Saved trips list, used by the Trip History screen.
final savedTripsProvider = FutureProvider<List<TripPlan>>((ref) async {
  final repo = ref.watch(plannerRepositoryProvider);
  final result = await repo.getSavedTrips();
  return result.when(success: (trips) => trips, failure: (_) => []);
});
