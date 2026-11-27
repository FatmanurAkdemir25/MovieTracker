import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  static const String _themeKey = 'app_theme_mode';
  final SharedPreferences? _prefs;

  ThemeCubit({SharedPreferences? prefs})
      : _prefs = prefs,
        super(ThemeMode.dark) {
    _loadTheme();
  }

  void _loadTheme() {
    if (_prefs == null) return;
    final isDark = _prefs.getBool(_themeKey);
    if (isDark != null) {
      emit(isDark ? ThemeMode.dark : ThemeMode.light);
    }
  }

  Future<void> toggleTheme() async {
    final newMode = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    emit(newMode);
    await _prefs?.setBool(_themeKey, newMode == ThemeMode.dark);
  }
}
