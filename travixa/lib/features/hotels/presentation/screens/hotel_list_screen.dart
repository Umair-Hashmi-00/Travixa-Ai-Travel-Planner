import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/state_views.dart';
import '../../domain/entities/hotel_entity.dart';
import '../providers/hotel_provider.dart';

class HotelListScreen extends ConsumerStatefulWidget {
  const HotelListScreen({super.key, required this.destination});

  final String destination;

  @override
  ConsumerState<HotelListScreen> createState() => _HotelListScreenState();
}

class _HotelListScreenState extends ConsumerState<HotelListScreen> {
  late final HotelSearchParams _params = HotelSearchParams(
    destination: widget.destination,
    checkIn: DateTime.now().add(const Duration(days: 7)),
    checkOut: DateTime.now().add(const Duration(days: 10)),
  );
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels > _scrollController.position.maxScrollExtent - 300) {
        ref.read(hotelListProvider(_params).notifier).loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hotelsAsync = ref.watch(hotelListProvider(_params));
    final currency = NumberFormat.simpleCurrency(name: 'USD');

    return Scaffold(
      appBar: AppBar(title: Text('Hotels in ${widget.destination}')),
      body: hotelsAsync.when(
        loading: () => const LoadingListView(itemCount: 5),
        error: (err, _) => ErrorStateView(
          message: err.toString(),
          onRetry: () => ref.read(hotelListProvider(_params).notifier).refresh(),
        ),
        data: (hotels) {
          if (hotels.isEmpty) {
            return const EmptyStateView(
              title: 'No hotels found',
              message: 'Try a different destination or adjust your dates.',
              icon: Icons.hotel_outlined,
            );
          }
          return RefreshIndicator(
            onRefresh: () => ref.read(hotelListProvider(_params).notifier).refresh(),
            child: ListView.separated(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: hotels.length + 1,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (context, i) {
                if (i == hotels.length) {
                  final hasMore = ref.read(hotelListProvider(_params).notifier).hasMore;
                  return hasMore
                      ? const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                        )
                      : const SizedBox.shrink();
                }
                return _HotelCard(hotel: hotels[i], currency: currency);
              },
            ),
          );
        },
      ),
    );
  }
}

class _HotelCard extends StatelessWidget {
  const _HotelCard({required this.hotel, required this.currency});

  final HotelEntity hotel;
  final NumberFormat currency;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: CachedNetworkImage(
              imageUrl: hotel.imageUrl,
              fit: BoxFit.cover,
              placeholder: (_, __) => Container(color: AppColors.cardTeal),
              errorWidget: (_, __, ___) => Container(color: AppColors.cardTeal),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(hotel.name, style: Theme.of(context).textTheme.titleMedium)),
                    const Icon(Icons.favorite_border_rounded, size: 20, color: AppColors.textSecondaryDark),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.star_rounded, size: 16, color: AppColors.primaryGold),
                    const SizedBox(width: 4),
                    Text('${hotel.rating.toStringAsFixed(1)} (${hotel.reviewCount})',
                        style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(width: 12),
                    const Icon(Icons.place_outlined, size: 14, color: AppColors.textSecondaryDark),
                    Text(' ${hotel.distanceFromCenterKm} km', style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: hotel.facilities
                      .take(3)
                      .map((f) => Chip(
                            label: Text(f, style: const TextStyle(fontSize: 11)),
                            padding: EdgeInsets.zero,
                            visualDensity: VisualDensity.compact,
                          ))
                      .toList(),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${currency.format(hotel.pricePerNight)} / night',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppColors.primaryGold),
                    ),
                    FilledButton(
                      onPressed: () {},
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primaryGold,
                        foregroundColor: AppColors.deepTeal,
                        minimumSize: const Size(0, 40),
                      ),
                      child: const Text('Book Now'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
