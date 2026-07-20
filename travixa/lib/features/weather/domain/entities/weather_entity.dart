import 'package:equatable/equatable.dart';

class WeatherEntity extends Equatable {
  const WeatherEntity({
    required this.cityName,
    required this.temperatureCelsius,
    required this.feelsLikeCelsius,
    required this.condition,
    required this.iconCode,
    required this.humidity,
    required this.windSpeedKph,
    required this.forecast,
  });

  final String cityName;
  final double temperatureCelsius;
  final double feelsLikeCelsius;
  final String condition; // e.g. "Clear", "Rain", "Clouds"
  final String iconCode;
  final int humidity;
  final double windSpeedKph;
  final List<DailyForecast> forecast;

  bool get hasRainAlert => condition.toLowerCase().contains('rain') || condition.toLowerCase().contains('storm');
  bool get hasHeatAlert => temperatureCelsius >= 35;

  @override
  List<Object?> get props =>
      [cityName, temperatureCelsius, feelsLikeCelsius, condition, iconCode, humidity, windSpeedKph, forecast];
}

class DailyForecast extends Equatable {
  const DailyForecast({
    required this.date,
    required this.minTemp,
    required this.maxTemp,
    required this.condition,
    required this.iconCode,
  });

  final DateTime date;
  final double minTemp;
  final double maxTemp;
  final String condition;
  final String iconCode;

  @override
  List<Object?> get props => [date, minTemp, maxTemp, condition, iconCode];
}
