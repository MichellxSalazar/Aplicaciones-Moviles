import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserPreferences {
  UserPreferences(this._preferences);
  final SharedPreferencesAsync _preferences;
  static const _nameKey = 'user_name';

  /// Nombre actual compartido; el título lo escucha para actualizarse.
  static final ValueNotifier<String> currentName = ValueNotifier<String>(
    'Estudiante',
  );

  Future<String> readName() async {
    final name = await _preferences.getString(_nameKey) ?? 'Estudiante';
    currentName.value = name;
    return name;
  }

  Future<void> saveName(String name) async {
    final trimmed = name.trim();
    await _preferences.setString(_nameKey, trimmed);
    currentName.value = trimmed;
  }
}
