import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_theme_type.dart';
import '../../core/constants/app_constants.dart';

class ThemeStorage {
  static const String _themeKey = AppConstants.themePreferenceKey;

  Future<void> saveThemePreference(AppThemeType themeType) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeKey, themeType.toJson());
  }

  Future<AppThemeType> getThemePreference() async {
    final prefs = await SharedPreferences.getInstance();
    final themeString = prefs.getString(_themeKey) ?? AppConstants.defaultTheme;
    return AppThemeTypeExtension.fromJson(themeString);
  }

  Future<bool> hasThemePreference() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_themeKey);
  }

  Future<void> clearThemePreference() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_themeKey);
  }
}

