import 'package:equatable/equatable.dart';

class HotelEntity extends Equatable {
  const HotelEntity({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.rating,
    required this.reviewCount,
    required this.pricePerNight,
    required this.currency,
    required this.distanceFromCenterKm,
    required this.facilities,
    required this.latitude,
    required this.longitude,
    required this.bookingUrl,
  });

  final String id;
  final String name;
  final String imageUrl;
  final double rating;
  final int reviewCount;
  final double pricePerNight;
  final String currency;
  final double distanceFromCenterKm;
  final List<String> facilities;
  final double latitude;
  final double longitude;
  final String bookingUrl;

  @override
  List<Object?> get props =>
      [id, name, imageUrl, rating, reviewCount, pricePerNight, currency, distanceFromCenterKm, facilities];
}
