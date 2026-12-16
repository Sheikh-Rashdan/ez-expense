import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefsManager {
  static final SharedPreferencesAsync asyncInstance = SharedPreferencesAsync();

  static Future<bool> getBool(String key, {bool defaultValue = false}) async {
    return (await asyncInstance.getBool(key)) ?? defaultValue;
  }

  static void setBool(String key, bool value) {
    asyncInstance.setBool(key, value);
  }
}
