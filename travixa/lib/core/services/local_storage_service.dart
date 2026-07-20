import 'package:hive_flutter/hive_flutter.dart';
import '../constants/app_constants.dart';

/// Thin convenience layer over Hive boxes.
///
/// Feature repositories that need offline caching (trips, favorites,
/// expenses) should open their own typed box through this service rather
/// than calling `Hive.openBox` directly, so box lifecycle stays in one
/// place and is easy to mock in tests.
class LocalStorageService {
  late Box _settingsBox;
  late Box _cacheBox;

  Future<void> init() async {
    _settingsBox = await Hive.openBox(AppConstants.hiveSettingsBox);
    _cacheBox = await Hive.openBox(AppConstants.hiveCacheBox);
    await Hive.openBox(AppConstants.hiveTripsBox);
    await Hive.openBox(AppConstants.hiveFavoritesBox);
    await Hive.openBox(AppConstants.hiveUserBox);
    await Hive.openBox(AppConstants.hiveExpensesBox);
  }

  // ---- Settings ----
  T? getSetting<T>(String key, {T? defaultValue}) =>
      _settingsBox.get(key, defaultValue: defaultValue) as T?;

  Future<void> setSetting<T>(String key, T value) => _settingsBox.put(key, value);

  // ---- Generic cache with expiry ----
  Future<void> cacheJson(String key, Map<String, dynamic> json, {Duration ttl = const Duration(hours: 6)}) {
    final expiresAt = DateTime.now().add(ttl).millisecondsSinceEpoch;
    return _cacheBox.put(key, {'expiresAt': expiresAt, 'data': json});
  }

  Map<String, dynamic>? readCachedJson(String key) {
    final raw = _cacheBox.get(key);
    if (raw == null) return null;
    final map = Map<String, dynamic>.from(raw as Map);
    final expiresAt = map['expiresAt'] as int;
    if (DateTime.now().millisecondsSinceEpoch > expiresAt) {
      _cacheBox.delete(key);
      return null;
    }
    return Map<String, dynamic>.from(map['data'] as Map);
  }

  Box box(String name) => Hive.box(name);
}
