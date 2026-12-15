import 'package:screen_activa/core/errors/app_exception.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract interface class StorageService {
  String? getString(String key);
  Future<void> setString(String key, String value);
  bool? getBool(String key);
  Future<void> setBool(String key, bool value);
  int? getInt(String key);
  Future<void> setInt(String key, int value);
}

final class SharedPreferencesStorageService implements StorageService {
  SharedPreferencesStorageService(this._preferences);

  final SharedPreferences _preferences;

  @override
  String? getString(String key) => _preferences.getString(key);

  @override
  Future<void> setString(String key, String value) async {
    final saved = await _preferences.setString(key, value);
    if (!saved) {
      throw StorageException('Failed to persist string for key "$key".');
    }
  }

  @override
  bool? getBool(String key) => _preferences.getBool(key);

  @override
  Future<void> setBool(String key, bool value) async {
    final saved = await _preferences.setBool(key, value);
    if (!saved) {
      throw StorageException('Failed to persist bool for key "$key".');
    }
  }

  @override
  int? getInt(String key) => _preferences.getInt(key);

  @override
  Future<void> setInt(String key, int value) async {
    final saved = await _preferences.setInt(key, value);
    if (!saved) {
      throw StorageException('Failed to persist int for key "$key".');
    }
  }
}
