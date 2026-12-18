import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefsManager {
  static final SharedPreferencesAsync asyncInstance = SharedPreferencesAsync();

  static Future<bool> getBool(String key, {bool defaultValue = false}) async {
    return (await asyncInstance.getBool(key)) ?? defaultValue;
  }

  static void setBool(String key, bool value) {
    asyncInstance.setBool(key, value);
  }

  static Future<int> getInt(String key, {int defaultValue = 0}) async {
    return (await asyncInstance.getInt(key)) ?? defaultValue;
  }

  static void setInt(String key, int value) {
    asyncInstance.setInt(key, value);
  }

  static Future<Map<String, dynamic>> getJson(
    String key, {
    required Map<String, dynamic> defaultValue,
  }) async {
    final String? retrievedJsonString = await asyncInstance.getString(key);
    return retrievedJsonString != null
        ? jsonDecode(retrievedJsonString)
        : defaultValue;
  }

  static void setJson(String key, Map<String, dynamic> json) {
    asyncInstance.setString(key, jsonEncode(json));
  }
}
