import 'package:equatable/equatable.dart';

/// User-provided inputs collected on the AI Trip Planner screen.
class TripRequest extends Equatable {
  const TripRequest({
    required this.destination,
    required this.startDate,
    required this.endDate,
    required this.budget,
    required this.travelers,
    required this.interests,
    required this.travelStyle,
  });

  final String destination;
  final DateTime startDate;
  final DateTime endDate;
  final double budget;
  final int travelers;
  final List<String> interests;
  final String travelStyle;

  int get durationInDays => endDate.difference(startDate).inDays + 1;

  @override
  List<Object?> get props => [destination, startDate, endDate, budget, travelers, interests, travelStyle];
}

class ItineraryActivity extends Equatable {
  const ItineraryActivity({
    required this.title,
    required this.category,
    required this.startTime,
    required this.durationMinutes,
    required this.estimatedCost,
    this.travelTimeMinutes = 0,
    this.notes,
  });

  final String title;
  final String category; // e.g. Food, Sightseeing, Transport, Rest
  final String startTime; // "09:00"
  final int durationMinutes;
  final double estimatedCost;
  final int travelTimeMinutes;
  final String? notes;

  @override
  List<Object?> get props => [title, category, startTime, durationMinutes, estimatedCost, travelTimeMinutes, notes];
}

class ItineraryDay extends Equatable {
  const ItineraryDay({required this.dayNumber, required this.date, required this.activities, required this.title});

  final int dayNumber;
  final DateTime date;
  final String title;
  final List<ItineraryActivity> activities;

  double get totalCost => activities.fold(0, (sum, a) => sum + a.estimatedCost);

  @override
  List<Object?> get props => [dayNumber, date, title, activities];
}

class BudgetBreakdown extends Equatable {
  const BudgetBreakdown({
    required this.hotelCost,
    required this.foodCost,
    required this.transportCost,
    required this.activitiesCost,
    required this.shoppingCost,
    required this.emergencyBuffer,
  });

  final double hotelCost;
  final double foodCost;
  final double transportCost;
  final double activitiesCost;
  final double shoppingCost;
  final double emergencyBuffer;

  double get total => hotelCost + foodCost + transportCost + activitiesCost + shoppingCost + emergencyBuffer;

  @override
  List<Object?> get props => [hotelCost, foodCost, transportCost, activitiesCost, shoppingCost, emergencyBuffer];
}

class TripPlan extends Equatable {
  const TripPlan({
    required this.id,
    required this.request,
    required this.days,
    required this.budgetBreakdown,
    required this.generatedAt,
  });

  final String id;
  final TripRequest request;
  final List<ItineraryDay> days;
  final BudgetBreakdown budgetBreakdown;
  final DateTime generatedAt;

  @override
  List<Object?> get props => [id, request, days, budgetBreakdown, generatedAt];
}
