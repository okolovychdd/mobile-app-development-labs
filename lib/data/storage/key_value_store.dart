/// Абстракція сховища «ключ → рядок». Єдина точка, що знає про конкретну
/// технологію (SharedPreferences сьогодні, REST/БД завтра).
abstract interface class KeyValueStore {
  Future<String?> read(String key);

  Future<void> write(String key, String value);

  Future<void> delete(String key);
}
