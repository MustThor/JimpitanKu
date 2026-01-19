import 'package:shared_preferences/shared_preferences.dart';

class ThemeService {
  static final ThemeService _instance = ThemeService._internal();

  factory ThemeService() => _instance;

  ThemeService._internal();

  static const String _themeKey = 'theme_mode';
  static const String _lightTheme = 'light';
  static const String _darkTheme = 'dark';
  static const String _systemTheme = 'system';

  Future<String?> getThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_themeKey);
  }

  Future<void> setThemeMode(String mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeKey, mode);
  }

  Future<void> setLightTheme() async {
    await setThemeMode(_lightTheme);
  }

  Future<void> setDarkTheme() async {
    await setThemeMode(_darkTheme);
  }

  Future<void> setSystemTheme() async {
    await setThemeMode(_systemTheme);
  }

  bool isLightTheme(String mode) {
    return mode == _lightTheme;
  }

  bool isDarkTheme(String mode) {
    return mode == _darkTheme;
  }

  bool isSystemTheme(String mode) {
    return mode == _systemTheme;
  }
}
