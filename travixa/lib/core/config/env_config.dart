import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Typed accessor around the values loaded from `.env` by [flutter_dotenv].
///
/// Call [EnvConfig.load] once in `main()` before `runApp`. Every getter
/// falls back to an empty string so the app never crashes on a missing key
/// during local development — repositories should treat blank keys as
/// "feature unavailable" and fall back to mock data where relevant.
class EnvConfig {
  const EnvConfig._();

  static Future<void> load() async {
    await dotenv.load(fileName: '.env');
  }

  static String _env(String key) => dotenv.env[key] ?? '';

  static String get appEnv => _env('APP_ENV').isEmpty ? 'development' : _env('APP_ENV');
  static bool get isProduction => appEnv == 'production';

  // Firebase
  static String get firebaseProjectId => _env('FIREBASE_PROJECT_ID');
  static String get firebaseApiKey => _env('FIREBASE_API_KEY');
  static String get firebaseStorageBucket => _env('FIREBASE_STORAGE_BUCKET');

  // Google
  static String get googlePlacesApiKey => _env('GOOGLE_PLACES_API_KEY');
  static String get googleDirectionsApiKey => _env('GOOGLE_DIRECTIONS_API_KEY');
  static String get googleSignInClientId => _env('GOOGLE_SIGN_IN_CLIENT_ID');

  // Weather
  static String get openWeatherApiKey => _env('OPENWEATHER_API_KEY');
  static String get openWeatherBaseUrl => _env('OPENWEATHER_BASE_URL').isEmpty
      ? 'https://api.openweathermap.org/data/2.5'
      : _env('OPENWEATHER_BASE_URL');

  // Flights
  static String get amadeusApiKey => _env('AMADEUS_API_KEY');
  static String get amadeusApiSecret => _env('AMADEUS_API_SECRET');
  static String get amadeusBaseUrl =>
      _env('AMADEUS_BASE_URL').isEmpty ? 'https://test.api.amadeus.com' : _env('AMADEUS_BASE_URL');

  // Hotels
  static String get bookingApiKey => _env('BOOKING_API_KEY');
  static bool get useMockHotels => _env('USE_MOCK_HOTELS') != 'false';

  // AI
  static String get aiProviderApiKey => _env('AI_PROVIDER_API_KEY');
  static String get aiProviderBaseUrl => _env('AI_PROVIDER_BASE_URL');
}
