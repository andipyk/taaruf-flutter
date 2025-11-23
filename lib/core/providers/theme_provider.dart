import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/app_theme_type.dart';
import '../../data/local_storage/theme_storage.dart';

// Theme Storage Provider
final themeStorageProvider = Provider<ThemeStorage>((ref) {
  return ThemeStorage();
});

// Theme State Notifier
class ThemeNotifier extends StateNotifier<AppThemeType> {
  final ThemeStorage _themeStorage;

  ThemeNotifier(this._themeStorage) : super(AppThemeType.ocean) {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final theme = await _themeStorage.getThemePreference();
    state = theme;
  }

  Future<void> setTheme(AppThemeType themeType) async {
    state = themeType;
    await _themeStorage.saveThemePreference(themeType);
  }

  Future<bool> hasThemePreference() async {
    return await _themeStorage.hasThemePreference();
  }
}

// Theme Provider
final themeProvider = StateNotifierProvider<ThemeNotifier, AppThemeType>((ref) {
  final themeStorage = ref.watch(themeStorageProvider);
  return ThemeNotifier(themeStorage);
});

