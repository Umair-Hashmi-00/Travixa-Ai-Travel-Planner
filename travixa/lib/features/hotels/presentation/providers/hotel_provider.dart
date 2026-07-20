import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/di/service_locator.dart';
import '../../domain/entities/hotel_entity.dart';
import '../../domain/repositories/hotel_repository.dart';

final hotelRepositoryProvider = Provider<HotelRepository>((ref) => sl<HotelRepository>());

class HotelSearchParams {
  const HotelSearchParams({required this.destination, required this.checkIn, required this.checkOut, this.guests = 1});
  final String destination;
  final DateTime checkIn;
  final DateTime checkOut;
  final int guests;
}

/// Paginated hotel list state: appends pages, tracks whether more data
/// exists, and exposes loading flags for both the initial fetch and
/// "load more" so the UI can show a bottom spinner without a full reload.
class HotelListController extends StateNotifier<AsyncValue<List<HotelEntity>>> {
  HotelListController(this._repository, this._params) : super(const AsyncValue.loading()) {
    _fetchPage(reset: true);
  }

  final HotelRepository _repository;
  final HotelSearchParams _params;
  int _page = 0;
  bool _hasMore = true;
  bool isLoadingMore = false;

  bool get hasMore => _hasMore;

  Future<void> _fetchPage({bool reset = false}) async {
    if (reset) {
      _page = 0;
      _hasMore = true;
      state = const AsyncValue.loading();
    }
    final result = await _repository.searchHotels(
      destination: _params.destination,
      checkIn: _params.checkIn,
      checkOut: _params.checkOut,
      guests: _params.guests,
      page: _page,
    );
    result.when(
      success: (hotels) {
        _hasMore = hotels.isNotEmpty;
        final current = reset ? <HotelEntity>[] : (state.valueOrNull ?? []);
        state = AsyncValue.data([...current, ...hotels]);
      },
      failure: (f) => state = AsyncValue.error(f.message, StackTrace.current),
    );
  }

  Future<void> refresh() => _fetchPage(reset: true);

  Future<void> loadMore() async {
    if (!_hasMore || isLoadingMore) return;
    isLoadingMore = true;
    _page++;
    await _fetchPage();
    isLoadingMore = false;
  }
}

final hotelListProvider =
    StateNotifierProvider.family<HotelListController, AsyncValue<List<HotelEntity>>, HotelSearchParams>(
  (ref, params) => HotelListController(ref.watch(hotelRepositoryProvider), params),
);
