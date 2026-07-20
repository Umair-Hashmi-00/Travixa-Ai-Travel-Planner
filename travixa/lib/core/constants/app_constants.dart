/// Static, non-secret constants used throughout Travixa.
class AppConstants {
  const AppConstants._();

  static const String appName = 'Travixa';
  static const String appTagline = 'Plan less. Travel more.';

  // Hive box names
  static const String hiveTripsBox = 'trips_box';
  static const String hiveFavoritesBox = 'favorites_box';
  static const String hiveSettingsBox = 'settings_box';
  static const String hiveUserBox = 'user_box';
  static const String hiveExpensesBox = 'expenses_box';
  static const String hiveCacheBox = 'cache_box';

  // Settings keys
  static const String keyThemeMode = 'theme_mode';
  static const String keyLocale = 'locale';
  static const String keyCurrency = 'currency';
  static const String keyOnboardingComplete = 'onboarding_complete';
  static const String keyGuestMode = 'guest_mode';

  // Pagination
  static const int defaultPageSize = 20;

  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);

  // Travel styles for the AI planner
  static const List<String> travelStyles = [
    'Luxury',
    'Budget',
    'Adventure',
    'Family',
    'Solo',
    'Business',
  ];

  static const List<String> interestTags = [
    'History',
    'Food',
    'Nature',
    'Nightlife',
    'Shopping',
    'Art & Culture',
    'Adventure',
    'Relaxation',
    'Hidden Gems',
  ];
}
