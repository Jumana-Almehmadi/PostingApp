import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefsHelper {
  static final SharedPrefsHelper _instance = SharedPrefsHelper._internal();

  late SharedPreferences _prefs; // copy of shared prefs

  SharedPrefsHelper._internal();

  factory SharedPrefsHelper() => _instance; // generate the copy

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance(); // give me a copy
  }

  String? getString(String key) {
    return _prefs.getString(key);
  }

  Future<void> setString(String key, String value) =>
      _prefs.setString(key, value);

  Future<void> clear() => _prefs.clear();
}
