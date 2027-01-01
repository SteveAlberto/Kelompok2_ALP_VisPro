import 'dart:convert';

import 'package:c_metric/domain/models/auth_session.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _keyAuthKey = 'cmetric_auth_key';
  static const String _keyCompanyName = 'cmetric_company_name';
  static const String _keyProfileCompleted = 'cmetric_profile_completed';
  static const String _keyCategoriesCache = 'cmetric_categories_cache';

  SharedPreferences? _prefs;
  String? _cachedAuthKey;

  Future<SharedPreferences> _getPrefs() async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  Future<void> saveSession(AuthSession session) async {
    _cachedAuthKey = session.authKey;
    final prefs = await _getPrefs();
    await prefs.setString(_keyAuthKey, session.authKey);
    await prefs.setString(_keyCompanyName, session.companyName);
    await prefs.setBool(_keyProfileCompleted, session.profileCompleted);
  }

  Future<AuthSession?> loadSession() async {
    final prefs = await _getPrefs();
    final authKey = prefs.getString(_keyAuthKey);
    if (authKey == null || authKey.isEmpty) {
      _cachedAuthKey = null;
      return null;
    }
    _cachedAuthKey = authKey;

    return AuthSession(
      authKey: authKey,
      companyName: prefs.getString(_keyCompanyName) ?? '',
      profileCompleted: prefs.getBool(_keyProfileCompleted) ?? false,
    );
  }

  Future<String?> loadAuthKey() async {
    if (_cachedAuthKey != null && _cachedAuthKey!.isNotEmpty) {
      return _cachedAuthKey;
    }
    final prefs = await _getPrefs();
    final authKey = prefs.getString(_keyAuthKey);
    if (authKey == null || authKey.isEmpty) {
      _cachedAuthKey = null;
      return null;
    }
    _cachedAuthKey = authKey;
    return authKey;
  }

  Future<String?> loadCompanyName() async {
    final prefs = await _getPrefs();
    final name = prefs.getString(_keyCompanyName);
    if (name == null || name.isEmpty) {
      return null;
    }
    return name;
  }

  Future<bool> isProfileCompleted() async {
    final prefs = await _getPrefs();
    return prefs.getBool(_keyProfileCompleted) ?? false;
  }

  Future<void> updateProfileCompleted(
    bool completed, {
    String? companyName,
  }) async {
    final prefs = await _getPrefs();
    await prefs.setBool(_keyProfileCompleted, completed);
    if (companyName != null && companyName.isNotEmpty) {
      await prefs.setString(_keyCompanyName, companyName);
    }
  }

  Future<void> clearSession() async {
    _cachedAuthKey = null;
    final prefs = await _getPrefs();
    await prefs.remove(_keyAuthKey);
    await prefs.remove(_keyCompanyName);
    await prefs.remove(_keyProfileCompleted);
  }

  Future<void> saveCategoriesCache(String jsonString) async {
    final prefs = await _getPrefs();
    await prefs.setString(_keyCategoriesCache, jsonString);
  }

  Future<void> saveCategoriesList(List<Map<String, dynamic>> categories) async {
    await saveCategoriesCache(jsonEncode(categories));
  }

  Future<List<Map<String, dynamic>>?> loadCategoriesCache() async {
    final prefs = await _getPrefs();
    final raw = prefs.getString(_keyCategoriesCache);
    if (raw == null || raw.isEmpty) {
      return null;
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded.whereType<Map<String, dynamic>>().toList();
      }
      if (decoded is Map<String, dynamic> && decoded['categories'] is List) {
        return (decoded['categories'] as List)
            .whereType<Map<String, dynamic>>()
            .toList();
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> clearCategoriesCache() async {
    final prefs = await _getPrefs();
    await prefs.remove(_keyCategoriesCache);
  }
}
