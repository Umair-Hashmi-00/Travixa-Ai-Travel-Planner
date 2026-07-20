import '../../../../core/utils/result.dart';
import '../entities/weather_entity.dart';

abstract class WeatherRepository {
  Future<Result<WeatherEntity>> getCurrentWeather({required double lat, required double lon, required String cityName});

  Future<Result<WeatherEntity>> getWeatherByCity(String cityName);
}
