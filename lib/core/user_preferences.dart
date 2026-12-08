import 'package:shared_preferences/shared_preferences.dart';

class UserPreferences {
  static const _userNameKey = 'user_name';
  static const _defaultUserName = 'Estudiante';

  final SharedPreferencesAsync _prefs;

  UserPreferences(this._prefs);

  Future<String> getUserName() async {
    return await _prefs.getString(_userNameKey) ?? _defaultUserName;
  }

  Future<void> setUserName(String name) async {
    await _prefs.setString(_userNameKey, name);
  }
}
