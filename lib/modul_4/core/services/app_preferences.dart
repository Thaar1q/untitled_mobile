import 'package:shared_preferences/shared_preferences.dart';

class AppPreferences {
  AppPreferences._();

  static const _themeIsDarkKey = 'theme_is_dark';

  static Future<bool?> getThemeIsDark() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_themeIsDarkKey);
  }

  static Future<void> setThemeIsDark(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_themeIsDarkKey, isDark);
  }
}
