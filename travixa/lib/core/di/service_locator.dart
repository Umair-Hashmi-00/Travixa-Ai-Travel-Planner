import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../features/authentication/data/repositories/auth_repository_impl.dart';
import '../../features/authentication/domain/repositories/auth_repository.dart';
import '../../features/hotels/data/repositories/hotel_repository_impl.dart';
import '../../features/hotels/domain/repositories/hotel_repository.dart';
import '../../features/planner/data/repositories/planner_repository_impl.dart';
import '../../features/planner/domain/repositories/planner_repository.dart';
import '../../features/weather/data/repositories/weather_repository_impl.dart';
import '../../features/weather/domain/repositories/weather_repository.dart';
import '../config/env_config.dart';
import '../network/api_client.dart';
import '../services/connectivity_service.dart';
import '../services/local_storage_service.dart';

/// Global service locator instance. Riverpod providers pull dependencies
/// from here so repositories/services stay singletons without needing a
/// giant `ProviderScope(overrides: [...])` list at app start.
final GetIt sl = GetIt.instance;

/// Registers every singleton/lazy-singleton used across the app.
/// Call once from `main()` before `runApp`.
Future<void> setupServiceLocator() async {
  // ---- External / infra ----
  await Hive.initFlutter();
  sl.registerLazySingleton<LocalStorageService>(() => LocalStorageService());
  await sl<LocalStorageService>().init();

  sl.registerLazySingleton<ConnectivityService>(() => ConnectivityService());

  // Named API clients per external service (different base URLs/keys).
  sl.registerLazySingleton<ApiClient>(
    () => ApiClient(baseUrl: EnvConfig.openWeatherBaseUrl),
    instanceName: 'weatherClient',
  );
  sl.registerLazySingleton<ApiClient>(
    () => ApiClient(baseUrl: EnvConfig.amadeusBaseUrl),
    instanceName: 'flightsClient',
  );
  sl.registerLazySingleton<ApiClient>(
    () => ApiClient(baseUrl: 'https://maps.googleapis.com/maps/api'),
    instanceName: 'placesClient',
  );

  // ---- Repositories ----
  sl.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl());

  sl.registerLazySingleton<WeatherRepository>(
    () => WeatherRepositoryImpl(sl<ApiClient>(instanceName: 'weatherClient')),
  );

  sl.registerLazySingleton<HotelRepository>(() => HotelRepositoryImpl());

  sl.registerLazySingleton<PlannerRepository>(
    () => PlannerRepositoryImpl(
      weatherRepository: sl<WeatherRepository>(),
      hotelRepository: sl<HotelRepository>(),
    ),
  );
}
