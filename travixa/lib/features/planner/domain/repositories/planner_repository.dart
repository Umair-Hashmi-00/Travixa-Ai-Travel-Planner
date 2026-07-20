import '../../../../core/utils/result.dart';
import '../entities/trip_plan_entity.dart';

abstract class PlannerRepository {
  /// Generates a complete day-by-day itinerary + budget breakdown for
  /// [request], optionally weather-adjusting activities (rain/heat).
  Future<Result<TripPlan>> generateItinerary(TripRequest request);

  Future<Result<void>> saveTrip(TripPlan plan);

  Future<Result<List<TripPlan>>> getSavedTrips();

  Future<Result<void>> deleteTrip(String tripId);
}
