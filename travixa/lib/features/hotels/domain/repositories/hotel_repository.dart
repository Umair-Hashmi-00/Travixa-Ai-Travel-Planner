import '../../../../core/utils/result.dart';
import '../entities/hotel_entity.dart';

abstract class HotelRepository {
  /// Returns a paginated list of hotels for [destination]. [page] is
  /// 0-indexed; results.length < pageSize signals the last page.
  Future<Result<List<HotelEntity>>> searchHotels({
    required String destination,
    required DateTime checkIn,
    required DateTime checkOut,
    required int guests,
    int page = 0,
    int pageSize = 20,
  });

  Future<Result<HotelEntity>> getHotelDetails(String hotelId);
}
