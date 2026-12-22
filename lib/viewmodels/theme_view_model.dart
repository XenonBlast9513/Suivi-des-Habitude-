import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeViewModel extends ChangeNotifier {
  ThemeViewModel(this._preferences)
      : _isDark = _preferences.getBool(_key) ?? false;

  static const _key = 'dark_theme_enabled';
  final SharedPreferences _preferences;
  bool _isDark;

  bool get isDark => _isDark;

  Future<void> toggle() async {
    _isDark = !_isDark;
    await _preferences.setBool(_key, _isDark);
    notifyListeners();
  }
}
