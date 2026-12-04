import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  static const String _themeKey = 'app_theme_mode';

  final SharedPreferences _preferences;

  ThemeCubit({
    required SharedPreferences preferences,
  })  : _preferences = preferences,
        super(_readTheme(preferences));

  static ThemeMode _readTheme(SharedPreferences preferences) {
    final savedTheme = preferences.getString(_themeKey);

    if (savedTheme == 'dark') {
      return ThemeMode.dark;
    }

    return ThemeMode.light;
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    emit(mode);

    await _preferences.setString(
      _themeKey,
      mode == ThemeMode.dark ? 'dark' : 'light',
    );
  }

  Future<void> toggleTheme() async {
    final newMode = state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;

    await setThemeMode(newMode);
  }
}
