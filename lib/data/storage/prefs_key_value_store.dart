import 'package:iot_home/data/storage/key_value_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Реалізація сховища на `shared_preferences`
/// (локальне збереження на пристрої).
class PrefsKeyValueStore implements KeyValueStore {
  PrefsKeyValueStore(this._prefs);

  static Future<PrefsKeyValueStore> create() async {
    return PrefsKeyValueStore(await SharedPreferences.getInstance());
  }

  final SharedPreferences _prefs;

  @override
  Future<String?> read(String key) async => _prefs.getString(key);

  @override
  Future<void> write(String key, String value) async {
    await _prefs.setString(key, value);
  }

  @override
  Future<void> delete(String key) async {
    await _prefs.remove(key);
  }
}
