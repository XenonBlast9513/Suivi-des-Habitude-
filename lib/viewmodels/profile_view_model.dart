import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileViewModel extends ChangeNotifier {
  ProfileViewModel(this._preferences)
      : _name = _preferences.getString(_key) ?? '';

  static const _key = 'profile_display_name';
  final SharedPreferences _preferences;
  String _name;

  String get name => _name;
  bool get hasName => _name.trim().isNotEmpty;

  Future<bool> saveName(String value) async {
    final cleaned = value.trim();
    if (cleaned.isEmpty) return false;
    _name = cleaned;
    await _preferences.setString(_key, cleaned);
    notifyListeners();
    return true;
  }
}
