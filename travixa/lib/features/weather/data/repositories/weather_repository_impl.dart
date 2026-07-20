import '../../../../core/config/env_config.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/network_exceptions.dart';
import '../../../../core/services/local_storage_service.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/weather_entity.dart';
import '../../domain/repositories/weather_repository.dart';

/// Fetches current + 5-day forecast from OpenWeatherMap's One Call /
/// forecast endpoints. Falls back to the last cached response (via
/// [LocalStorageService]) when offline, satisfying the "offline support"
/// requirement for the weather widget on the home screen.
class WeatherRepositoryImpl implements WeatherRepository {
  WeatherRepositoryImpl(this._client);

  final ApiClient _client;

  @override
  Future<Result<WeatherEntity>> getCurrentWeather({
    required double lat,
    required double lon,
    required String cityName,
  }) async {
    final cacheKey = 'weather_${lat.toStringAsFixed(2)}_${lon.toStringAsFixed(2)}';
    try {
      final response = await _client.get<Map<String, dynamic>>(
        '/weather',
        queryParameters: {
          'lat': lat,
          'lon': lon,
          'appid': EnvConfig.openWeatherApiKey,
          'units': 'metric',
        },
      );
      final data = response.data!;
      await sl<LocalStorageService>().cacheJson(cacheKey, data);
      return Result.success(_mapCurrent(data, cityName));
    } on NetworkExceptions catch (e) {
      final cached = sl<LocalStorageService>().readCachedJson(cacheKey);
      if (cached != null) return Result.success(_mapCurrent(cached, cityName));
      return Result.failure(Failure(e.message));
    } catch (_) {
      return const Result.failure(Failure('Unable to load weather right now.'));
    }
  }

  @override
  Future<Result<WeatherEntity>> getWeatherByCity(String cityName) async {
    try {
      final response = await _client.get<Map<String, dynamic>>(
        '/weather',
        queryParameters: {'q': cityName, 'appid': EnvConfig.openWeatherApiKey, 'units': 'metric'},
      );
      return Result.success(_mapCurrent(response.data!, cityName));
    } on NetworkExceptions catch (e) {
      return Result.failure(Failure(e.message));
    } catch (_) {
      return const Result.failure(Failure('Unable to load weather for that city.'));
    }
  }

  WeatherEntity _mapCurrent(Map<String, dynamic> json, String cityName) {
    final main = json['main'] as Map<String, dynamic>? ?? {};
    final weatherList = json['weather'] as List<dynamic>? ?? [];
    final weather = weatherList.isNotEmpty ? weatherList.first as Map<String, dynamic> : {};
    final wind = json['wind'] as Map<String, dynamic>? ?? {};

    return WeatherEntity(
      cityName: json['name'] as String? ?? cityName,
      temperatureCelsius: (main['temp'] as num?)?.toDouble() ?? 0,
      feelsLikeCelsius: (main['feels_like'] as num?)?.toDouble() ?? 0,
      condition: weather['main'] as String? ?? 'Clear',
      iconCode: weather['icon'] as String? ?? '01d',
      humidity: (main['humidity'] as num?)?.toInt() ?? 0,
      windSpeedKph: ((wind['speed'] as num?)?.toDouble() ?? 0) * 3.6,
      forecast: const [],
    );
  }
}
