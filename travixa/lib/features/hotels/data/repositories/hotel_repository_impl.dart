import 'dart:math';
import '../../../../core/config/env_config.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/hotel_entity.dart';
import '../../domain/repositories/hotel_repository.dart';

/// Hotel search/details repository.
///
/// When [EnvConfig.useMockHotels] is true (the default until a real
/// Booking.com/RapidAPI key is configured in `.env`), this returns
/// deterministic mock data shaped exactly like [HotelEntity] so the UI,
/// pagination, and booking flow can be built and tested end-to-end before
/// the paid API key is wired in. Swap `_fetchMock` for a real
/// [ApiClient] call against the Booking API once a key is available —
/// the public interface does not change.
class HotelRepositoryImpl implements HotelRepository {
  static const _facilityPool = [
    'Free WiFi', 'Pool', 'Breakfast Included', 'Spa', 'Gym', 'Airport Shuttle', 'Pet Friendly', 'Bar',
  ];

  @override
  Future<Result<List<HotelEntity>>> searchHotels({
    required String destination,
    required DateTime checkIn,
    required DateTime checkOut,
    required int guests,
    int page = 0,
    int pageSize = 20,
  }) async {
    if (EnvConfig.useMockHotels) {
      await Future.delayed(const Duration(milliseconds: 400));
      final rnd = Random(destination.hashCode + page);
      final hotels = List.generate(pageSize, (i) {
        final index = page * pageSize + i;
        return HotelEntity(
          id: '$destination-hotel-$index',
          name: '${_hotelNamePrefix(rnd)} $destination',
          imageUrl: 'https://picsum.photos/seed/$destination$index/600/400',
          rating: (3.5 + rnd.nextDouble() * 1.5).clamp(3.5, 5.0),
          reviewCount: 50 + rnd.nextInt(2000),
          pricePerNight: (60 + rnd.nextInt(340)).toDouble(),
          currency: 'USD',
          distanceFromCenterKm: double.parse((rnd.nextDouble() * 8).toStringAsFixed(1)),
          facilities: (_facilityPool..shuffle(rnd)).take(4).toList(),
          latitude: 0,
          longitude: 0,
          bookingUrl: 'https://booking.com/mock/$destination-hotel-$index',
        );
      });
      // Simulate exhausting results after ~4 pages so pagination UI has an end state.
      if (page >= 4) return const Result.success([]);
      return Result.success(hotels);
    }

    // TODO: Replace with a real ApiClient(baseUrl: EnvConfig.bookingApiHost)
    // call once a Booking.com / RapidAPI key is configured, mapping the
    // vendor response JSON into HotelEntity here.
    return const Result.failure(Failure('Hotel search is not configured yet.'));
  }

  @override
  Future<Result<HotelEntity>> getHotelDetails(String hotelId) async {
    if (EnvConfig.useMockHotels) {
      await Future.delayed(const Duration(milliseconds: 250));
      return Result.success(
        HotelEntity(
          id: hotelId,
          name: 'Travixa Partner Hotel',
          imageUrl: 'https://picsum.photos/seed/$hotelId/800/500',
          rating: 4.6,
          reviewCount: 812,
          pricePerNight: 145,
          currency: 'USD',
          distanceFromCenterKm: 1.2,
          facilities: _facilityPool.take(5).toList(),
          latitude: 0,
          longitude: 0,
          bookingUrl: 'https://booking.com/mock/$hotelId',
        ),
      );
    }
    return const Result.failure(Failure('Hotel details are not configured yet.'));
  }

  String _hotelNamePrefix(Random rnd) {
    const prefixes = ['Grand', 'Royal', 'Sunset', 'Harbor', 'Central', 'Boutique', 'The Plaza', 'Skyline'];
    return prefixes[rnd.nextInt(prefixes.length)];
  }
}
