import 'package:shared_preferences/shared_preferences.dart';

abstract interface class UserPreferences {
  Future<String> readName();
  Future<void> saveName(String name);
}

class SharedUserPreferences implements UserPreferences {
  SharedUserPreferences(this._preferences);

  final SharedPreferencesAsync _preferences;
  static const _nameKey = 'user_name';

  @override
  Future<String> readName() async =>
      await _preferences.getString(_nameKey) ?? 'Estudiante';

  @override
  Future<void> saveName(String name) async {
    await _preferences.setString(_nameKey, name.trim());
  }
}
