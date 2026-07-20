import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import '../../../../core/utils/result.dart';
import '../../../weather/domain/entities/weather_entity.dart';
import '../../../weather/presentation/providers/weather_provider.dart';

/// Fetches weather for the device's current location, falling back to a
/// friendly "location unavailable" failure that the home screen widget
/// can render as an empty state without crashing (e.g. denied permission,
/// desktop/simulator without GPS).
final homeWeatherProvider = FutureProvider<Result<WeatherEntity>>((ref) async {
  try {
    final permission = await Geolocator.checkPermission();
    LocationPermission granted = permission;
    if (permission == LocationPermission.denied) {
      granted = await Geolocator.requestPermission();
    }
    if (granted == LocationPermission.denied || granted == LocationPermission.deniedForever) {
      return const Result.failure(Failure('Location permission is required for local weather.'));
    }

    final position = await Geolocator.getCurrentPosition();
    final repo = ref.watch(weatherRepositoryProvider);
    return repo.getCurrentWeather(lat: position.latitude, lon: position.longitude, cityName: 'Your location');
  } catch (_) {
    return const Result.failure(Failure('Unable to determine your location.'));
  }
});

class PopularDestination {
  const PopularDestination({required this.name, required this.country, required this.imageSeed, required this.rating});
  final String name;
  final String country;
  final String imageSeed;
  final double rating;
}

/// Curated list for the home screen carousels. In production this would
/// come from a `home_repository` backed by Firestore ("trending" /
/// "recommended" collections) — kept static here to avoid depending on a
/// live Firestore project during initial development.
final popularDestinationsProvider = Provider<List<PopularDestination>>((ref) => const [
      PopularDestination(name: 'Bali', country: 'Indonesia', imageSeed: 'bali', rating: 4.8),
      PopularDestination(name: 'Kyoto', country: 'Japan', imageSeed: 'kyoto', rating: 4.9),
      PopularDestination(name: 'Santorini', country: 'Greece', imageSeed: 'santorini', rating: 4.7),
      PopularDestination(name: 'Machu Picchu', country: 'Peru', imageSeed: 'machupicchu', rating: 4.9),
      PopularDestination(name: 'Cape Town', country: 'South Africa', imageSeed: 'capetown', rating: 4.6),
    ]);
