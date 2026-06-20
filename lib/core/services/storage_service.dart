import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';

import '../constants/app_constants.dart';

/// Local persistence backed by Hive.
///
/// To keep the project free of build_runner code-gen, complex objects are
/// stored as JSON strings. Typed Hive adapters can be added later without
/// changing the call sites.
class StorageService {
  late Box<dynamic> _settings;
  late Box<dynamic> _cache;
  late Box<dynamic> _session;

  /// Must be called once during app start, after [Hive.initFlutter].
  Future<void> init() async {
    _settings = await Hive.openBox<dynamic>(AppConstants.settingsBox);
    _cache = await Hive.openBox<dynamic>(AppConstants.cacheBox);
    _session = await Hive.openBox<dynamic>(AppConstants.sessionBox);
  }

  // ---- Settings ----------------------------------------------------------
  T? getSetting<T>(String key, {T? defaultValue}) =>
      _settings.get(key, defaultValue: defaultValue) as T?;

  Future<void> setSetting(String key, dynamic value) =>
      _settings.put(key, value);

  // ---- Generic JSON cache -----------------------------------------------
  Future<void> putJson(String key, Map<String, dynamic> json) =>
      _cache.put(key, jsonEncode(json));

  Map<String, dynamic>? getJson(String key) {
    final Object? raw = _cache.get(key);
    if (raw is String && raw.isNotEmpty) {
      return jsonDecode(raw) as Map<String, dynamic>;
    }
    return null;
  }

  Future<void> putJsonList(String key, List<Map<String, dynamic>> items) =>
      _cache.put(key, jsonEncode(items));

  List<Map<String, dynamic>> getJsonList(String key) {
    final Object? raw = _cache.get(key);
    if (raw is String && raw.isNotEmpty) {
      final List<dynamic> list = jsonDecode(raw) as List<dynamic>;
      return list.cast<Map<String, dynamic>>();
    }
    return <Map<String, dynamic>>[];
  }

  Future<void> removeCache(String key) => _cache.delete(key);

  // ---- Session ----------------------------------------------------------
  Future<void> putSession(String key, dynamic value) =>
      _session.put(key, value);

  T? getSession<T>(String key) => _session.get(key) as T?;

  Future<void> clearSession() => _session.clear();
}
