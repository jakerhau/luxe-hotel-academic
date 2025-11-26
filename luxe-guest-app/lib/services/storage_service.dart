import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

/// Storage service for managing local data
class StorageService {
  // Singleton pattern
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  SharedPreferences? _prefs;

  /// Initialize storage service
  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
  }

  /// Save a string value
  Future<bool> setString(String key, String value) async {
    return await _prefs?.setString(key, value) ?? false;
  }

  /// Get a string value
  String? getString(String key) {
    return _prefs?.getString(key);
  }

  /// Save an integer value
  Future<bool> setInt(String key, int value) async {
    return await _prefs?.setInt(key, value) ?? false;
  }

  /// Get an integer value
  int? getInt(String key) {
    return _prefs?.getInt(key);
  }

  /// Save a boolean value
  Future<bool> setBool(String key, bool value) async {
    return await _prefs?.setBool(key, value) ?? false;
  }

  /// Get a boolean value
  bool? getBool(String key) {
    return _prefs?.getBool(key);
  }

  /// Save a double value
  Future<bool> setDouble(String key, double value) async {
    return await _prefs?.setDouble(key, value) ?? false;
  }

  /// Get a double value
  double? getDouble(String key) {
    return _prefs?.getDouble(key);
  }

  /// Save a list of strings
  Future<bool> setStringList(String key, List<String> value) async {
    return await _prefs?.setStringList(key, value) ?? false;
  }

  /// Get a list of strings
  List<String>? getStringList(String key) {
    return _prefs?.getStringList(key);
  }

  /// Save an object as JSON
  Future<bool> setObject(String key, Map<String, dynamic> value) async {
    final jsonString = jsonEncode(value);
    return await setString(key, jsonString);
  }

  /// Get an object from JSON
  Map<String, dynamic>? getObject(String key) {
    final jsonString = getString(key);
    if (jsonString != null) {
      try {
        return jsonDecode(jsonString) as Map<String, dynamic>;
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  /// Remove a value
  Future<bool> remove(String key) async {
    return await _prefs?.remove(key) ?? false;
  }

  /// Clear all values
  Future<bool> clear() async {
    return await _prefs?.clear() ?? false;
  }

  /// Check if a key exists
  bool containsKey(String key) {
    return _prefs?.containsKey(key) ?? false;
  }

  /// Get all keys
  Set<String> getKeys() {
    return _prefs?.getKeys() ?? {};
  }

  /// Get all storage data as a map
  Map<String, dynamic> getAllData() {
    final keys = getKeys();
    final Map<String, dynamic> data = {};

    for (final key in keys) {
      final value = _prefs?.get(key);
      data[key] = value;
    }

    return data;
  }
}
