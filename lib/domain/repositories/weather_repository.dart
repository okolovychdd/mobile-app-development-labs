import 'package:iot_home/domain/models/weather_snapshot.dart';

/// Помилка мережевого шару з текстом, придатним для показу користувачу.
class WeatherException implements Exception {
  const WeatherException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Контракт джерела погоди.
///
/// UI залежить лише від цього інтерфейсу: локальне сховище та HTTP-клієнт
/// можна замінити, не змінюючи екранів (той самий підхід, що в ЛР3).
abstract interface class WeatherRepository {
  /// Повертає актуальні дані або останній кеш, якщо мережа недоступна.
  Future<WeatherSnapshot> load();

  /// Звільняє ресурси HTTP-клієнта.
  void dispose();
}
