import 'package:flutter_test/flutter_test.dart';
import 'package:travixa/features/planner/domain/entities/trip_plan_entity.dart';

void main() {
  group('BudgetBreakdown', () {
    test('total sums all category costs', () {
      const budget = BudgetBreakdown(
        hotelCost: 350,
        foodCost: 200,
        transportCost: 150,
        activitiesCost: 200,
        shoppingCost: 50,
        emergencyBuffer: 50,
      );

      expect(budget.total, 1000);
    });
  });

  group('TripRequest', () {
    test('durationInDays is inclusive of both start and end date', () {
      final request = TripRequest(
        destination: 'Bali',
        startDate: DateTime(2026, 8, 1),
        endDate: DateTime(2026, 8, 5),
        budget: 1500,
        travelers: 2,
        interests: const ['Nature', 'Food'],
        travelStyle: 'Adventure',
      );

      expect(request.durationInDays, 5);
    });
  });

  group('ItineraryDay', () {
    test('totalCost sums all activity costs for the day', () {
      final day = ItineraryDay(
        dayNumber: 1,
        date: DateTime(2026, 8, 1),
        title: 'Arrival Day',
        activities: const [
          ItineraryActivity(
            title: 'Airport Pickup',
            category: 'Transport',
            startTime: '10:00',
            durationMinutes: 60,
            estimatedCost: 25,
          ),
          ItineraryActivity(
            title: 'Hotel Check-in',
            category: 'Logistics',
            startTime: '11:30',
            durationMinutes: 30,
            estimatedCost: 0,
          ),
        ],
      );

      expect(day.totalCost, 25);
    });
  });
}
