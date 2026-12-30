import 'package:shared_preferences/shared_preferences.dart';

// غلاف بسيط حول SharedPreferences: مخزن صغير (مفتاح وقيمة) على الجهاز.
class LocalStorage {
  static late SharedPreferences _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static String? getText(String key) => _prefs.getString(key);

  static Future<void> setText(String key, String value) async {
    await _prefs.setString(key, value);
  }
}
