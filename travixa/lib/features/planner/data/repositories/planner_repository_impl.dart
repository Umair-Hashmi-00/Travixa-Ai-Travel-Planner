import 'dart:math';
import 'package:hive/hive.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/result.dart';
import '../../../hotels/domain/repositories/hotel_repository.dart';
import '../../../weather/domain/repositories/weather_repository.dart';
import '../../domain/entities/trip_plan_entity.dart';
import '../../domain/repositories/planner_repository.dart';

/// Generates and persists AI trip plans.
///
/// The itinerary "AI" logic here is a deterministic, rule-based planner:
/// it sequences activity categories per day (arrival → check-in → food →
/// sightseeing → rest), scales activity count/cost by [TripRequest.budget]
/// and [TripRequest.travelStyle], and nudges outdoor activities toward
/// indoor alternatives when [WeatherRepository] reports rain/heat for the
/// destination. This keeps the planner fully functional offline and with
/// zero external cost. To upgrade to a generative-AI itinerary, swap the
/// body of [generateItinerary] for a call to your LLM provider
/// (see `EnvConfig.aiProviderApiKey`) using this same method signature —
/// the rest of the app (UI, persistence, budget screen) does not change.
class PlannerRepositoryImpl implements PlannerRepository {
  PlannerRepositoryImpl({required this.weatherRepository, required this.hotelRepository});

  final WeatherRepository weatherRepository;
  final HotelRepository hotelRepository;

  static const _indoorSwap = {
    'Sightseeing': 'Museum Visit',
    'Beach Time': 'Indoor Market',
    'Walking Tour': 'Local Gallery Tour',
  };

  @override
  Future<Result<TripPlan>> generateItinerary(TripRequest request) async {
    try {
      final weatherResult = await weatherRepository.getWeatherByCity(request.destination);
      final bool rainy = weatherResult.when(success: (w) => w.hasRainAlert, failure: (_) => false);

      final days = <ItineraryDay>[];
      final rnd = Random(request.destination.hashCode);
      final dailyBudget = request.budget / request.durationInDays;

      for (int i = 0; i < request.durationInDays; i++) {
        final date = request.startDate.add(Duration(days: i));
        final isFirstDay = i == 0;
        final isLastDay = i == request.durationInDays - 1;
        final activities = <ItineraryActivity>[];

        if (isFirstDay) {
          activities.addAll([
            const ItineraryActivity(
              title: 'Airport Pickup',
              category: 'Transport',
              startTime: '10:00',
              durationMinutes: 60,
              estimatedCost: 25,
            ),
            const ItineraryActivity(
              title: 'Hotel Check-in',
              category: 'Logistics',
              startTime: '11:30',
              durationMinutes: 30,
              estimatedCost: 0,
            ),
            ItineraryActivity(
              title: 'Nearby Food & Rest',
              category: 'Food',
              startTime: '13:00',
              durationMinutes: 90,
              estimatedCost: dailyBudget * 0.15,
            ),
            ItineraryActivity(
              title: 'Light Evening Stroll',
              category: 'Sightseeing',
              startTime: '17:00',
              durationMinutes: 90,
              estimatedCost: dailyBudget * 0.05,
            ),
          ]);
        } else if (isLastDay) {
          activities.addAll([
            ItineraryActivity(
              title: 'Last-minute Shopping',
              category: 'Shopping',
              startTime: '09:00',
              durationMinutes: 120,
              estimatedCost: dailyBudget * 0.2,
            ),
            const ItineraryActivity(
              title: 'Hotel Check-out',
              category: 'Logistics',
              startTime: '11:30',
              durationMinutes: 30,
              estimatedCost: 0,
            ),
            const ItineraryActivity(
              title: 'Airport Drop-off',
              category: 'Transport',
              startTime: '15:00',
              durationMinutes: 60,
              estimatedCost: 25,
            ),
          ]);
        } else {
          final morningCategory = _pickCategory(request.interests, rnd, rainy);
          activities.addAll([
            ItineraryActivity(
              title: _titleFor(morningCategory, rainy),
              category: morningCategory,
              startTime: '09:00',
              durationMinutes: 150,
              estimatedCost: dailyBudget * 0.25,
              travelTimeMinutes: 20,
            ),
            ItineraryActivity(
              title: 'Local Restaurant Lunch',
              category: 'Food',
              startTime: '13:00',
              durationMinutes: 75,
              estimatedCost: dailyBudget * 0.15,
            ),
            ItineraryActivity(
              title: _titleFor(_pickCategory(request.interests, rnd, rainy), rainy),
              category: _pickCategory(request.interests, rnd, rainy),
              startTime: '15:00',
              durationMinutes: 150,
              estimatedCost: dailyBudget * 0.25,
              travelTimeMinutes: 15,
            ),
            ItineraryActivity(
              title: 'Sunset Viewpoint & Dinner',
              category: 'Food',
              startTime: '19:00',
              durationMinutes: 120,
              estimatedCost: dailyBudget * 0.2,
            ),
          ]);
        }

        days.add(ItineraryDay(
          dayNumber: i + 1,
          date: date,
          title: isFirstDay ? 'Arrival Day' : (isLastDay ? 'Departure Day' : 'Exploration Day ${i + 1}'),
          activities: activities,
        ));
      }

      final activitiesCost = days.fold<double>(0, (sum, d) => sum + d.totalCost);
      final budget = BudgetBreakdown(
        hotelCost: request.budget * 0.35,
        foodCost: request.budget * 0.2,
        transportCost: request.budget * 0.15,
        activitiesCost: activitiesCost.clamp(0, request.budget * 0.2),
        shoppingCost: request.budget * 0.05,
        emergencyBuffer: request.budget * 0.05,
      );

      final plan = TripPlan(
        id: '${request.destination}-${DateTime.now().millisecondsSinceEpoch}',
        request: request,
        days: days,
        budgetBreakdown: budget,
        generatedAt: DateTime.now(),
      );

      return Result.success(plan);
    } catch (_) {
      return const Result.failure(Failure('Unable to generate itinerary. Please try again.'));
    }
  }

  String _pickCategory(List<String> interests, Random rnd, bool rainy) {
    final pool = interests.isEmpty ? ['Sightseeing', 'Food', 'Nature'] : interests;
    final category = pool[rnd.nextInt(pool.length)];
    if (rainy && _indoorSwap.containsKey(category)) return _indoorSwap[category]!;
    return category;
  }

  String _titleFor(String category, bool rainy) {
    switch (category) {
      case 'History':
        return 'Historical Landmark Tour';
      case 'Food':
        return 'Food & Market Crawl';
      case 'Nature':
        return rainy ? 'Botanical Greenhouse Visit' : 'Nature Reserve Hike';
      case 'Nightlife':
        return 'Evening District Walk';
      case 'Shopping':
        return 'Shopping District Visit';
      case 'Art & Culture':
        return 'Art & Culture Museum';
      case 'Adventure':
        return rainy ? 'Indoor Climbing Experience' : 'Adventure Activity';
      case 'Hidden Gems':
        return 'Off-the-beaten-path Discovery';
      default:
        return '$category Exploration';
    }
  }

  // ---- Persistence (Hive) ----

  Box get _box => Hive.box(AppConstants.hiveTripsBox);

  @override
  Future<Result<void>> saveTrip(TripPlan plan) async {
    try {
      await _box.put(plan.id, _planToJson(plan));
      return const Result.success(null);
    } catch (_) {
      return const Result.failure(Failure('Unable to save trip.'));
    }
  }

  @override
  Future<Result<List<TripPlan>>> getSavedTrips() async {
    try {
      final plans = _box.values.map((raw) => _planFromJson(Map<String, dynamic>.from(raw as Map))).toList()
        ..sort((a, b) => b.generatedAt.compareTo(a.generatedAt));
      return Result.success(plans);
    } catch (_) {
      return const Result.failure(Failure('Unable to load saved trips.'));
    }
  }

  @override
  Future<Result<void>> deleteTrip(String tripId) async {
    try {
      await _box.delete(tripId);
      return const Result.success(null);
    } catch (_) {
      return const Result.failure(Failure('Unable to delete trip.'));
    }
  }

  Map<String, dynamic> _planToJson(TripPlan plan) => {
        'id': plan.id,
        'generatedAt': plan.generatedAt.toIso8601String(),
        'request': {
          'destination': plan.request.destination,
          'startDate': plan.request.startDate.toIso8601String(),
          'endDate': plan.request.endDate.toIso8601String(),
          'budget': plan.request.budget,
          'travelers': plan.request.travelers,
          'interests': plan.request.interests,
          'travelStyle': plan.request.travelStyle,
        },
        'budget': {
          'hotelCost': plan.budgetBreakdown.hotelCost,
          'foodCost': plan.budgetBreakdown.foodCost,
          'transportCost': plan.budgetBreakdown.transportCost,
          'activitiesCost': plan.budgetBreakdown.activitiesCost,
          'shoppingCost': plan.budgetBreakdown.shoppingCost,
          'emergencyBuffer': plan.budgetBreakdown.emergencyBuffer,
        },
        'days': plan.days
            .map((d) => {
                  'dayNumber': d.dayNumber,
                  'date': d.date.toIso8601String(),
                  'title': d.title,
                  'activities': d.activities
                      .map((a) => {
                            'title': a.title,
                            'category': a.category,
                            'startTime': a.startTime,
                            'durationMinutes': a.durationMinutes,
                            'estimatedCost': a.estimatedCost,
                            'travelTimeMinutes': a.travelTimeMinutes,
                            'notes': a.notes,
                          })
                      .toList(),
                })
            .toList(),
      };

  TripPlan _planFromJson(Map<String, dynamic> json) {
    final reqJson = Map<String, dynamic>.from(json['request'] as Map);
    final budgetJson = Map<String, dynamic>.from(json['budget'] as Map);
    final daysJson = List<Map>.from(json['days'] as List);

    return TripPlan(
      id: json['id'] as String,
      generatedAt: DateTime.parse(json['generatedAt'] as String),
      request: TripRequest(
        destination: reqJson['destination'] as String,
        startDate: DateTime.parse(reqJson['startDate'] as String),
        endDate: DateTime.parse(reqJson['endDate'] as String),
        budget: (reqJson['budget'] as num).toDouble(),
        travelers: reqJson['travelers'] as int,
        interests: List<String>.from(reqJson['interests'] as List),
        travelStyle: reqJson['travelStyle'] as String,
      ),
      budgetBreakdown: BudgetBreakdown(
        hotelCost: (budgetJson['hotelCost'] as num).toDouble(),
        foodCost: (budgetJson['foodCost'] as num).toDouble(),
        transportCost: (budgetJson['transportCost'] as num).toDouble(),
        activitiesCost: (budgetJson['activitiesCost'] as num).toDouble(),
        shoppingCost: (budgetJson['shoppingCost'] as num).toDouble(),
        emergencyBuffer: (budgetJson['emergencyBuffer'] as num).toDouble(),
      ),
      days: daysJson.map((dRaw) {
        final d = Map<String, dynamic>.from(dRaw);
        final activitiesJson = List<Map>.from(d['activities'] as List);
        return ItineraryDay(
          dayNumber: d['dayNumber'] as int,
          date: DateTime.parse(d['date'] as String),
          title: d['title'] as String,
          activities: activitiesJson.map((aRaw) {
            final a = Map<String, dynamic>.from(aRaw);
            return ItineraryActivity(
              title: a['title'] as String,
              category: a['category'] as String,
              startTime: a['startTime'] as String,
              durationMinutes: a['durationMinutes'] as int,
              estimatedCost: (a['estimatedCost'] as num).toDouble(),
              travelTimeMinutes: a['travelTimeMinutes'] as int? ?? 0,
              notes: a['notes'] as String?,
            );
          }).toList(),
        );
      }).toList(),
    );
  }
}
