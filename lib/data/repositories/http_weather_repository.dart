import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:iot_home/data/storage/key_value_store.dart';
import 'package:iot_home/domain/models/weather_snapshot.dart';
import 'package:iot_home/domain/repositories/weather_repository.dart';

/// Мережева реалізація [WeatherRepository] з кешем в [KeyValueStore].
///
/// Стратегія «offline-first»: спочатку мережа → успіх зберігаємо в кеш;
/// будь-яка помилка (мережа, таймаут, статус ≠ 2xx, битий JSON) → кеш.
class HttpWeatherRepository implements WeatherRepository {
  HttpWeatherRepository({
    required this.store,
    http.Client? client,
    this.latitude = 49.35,
    this.longitude = 23.5,
    this.baseUrl = 'https://api.open-meteo.com/v1/forecast',
  }) : _client = client ?? http.Client();

  static const String cacheKey = 'weather:last';

  final KeyValueStore store;
  final double latitude;
  final double longitude;
  final String baseUrl;
  final http.Client _client;

  @override
  Future<WeatherSnapshot> load() async {
    try {
      return await _fromNetwork();
    } on WeatherException {
      return _fromCache();
    } on FormatException {
      return _fromCache();
    } on Exception {
      return _fromCache();
    }
  }

  Future<WeatherSnapshot> _fromNetwork() async {
    final Uri uri = Uri.parse(baseUrl).replace(
      queryParameters: <String, String>{
        'latitude': '$latitude',
        'longitude': '$longitude',
        'current': 'temperature_2m,relative_humidity_2m',
        'timezone': 'auto',
      },
    );
    final http.Response response = await _client.get(uri);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw WeatherException('Сервер повернув ${response.statusCode}');
    }
    final Map<String, dynamic> json =
        jsonDecode(response.body) as Map<String, dynamic>;
    final WeatherSnapshot snapshot = WeatherSnapshot.fromJson(json);
    await store.write(cacheKey, jsonEncode(snapshot.toJson()));
    return snapshot;
  }

  Future<WeatherSnapshot> _fromCache() async {
    final String? raw = await store.read(cacheKey);
    if (raw == null) {
      throw const WeatherException(
        'Немає з’єднання і немає збережених даних погоди',
      );
    }
    final Map<String, dynamic> json = jsonDecode(raw) as Map<String, dynamic>;
    return WeatherSnapshot.fromJson(json).copyWith(isFromCache: true);
  }

  @override
  void dispose() => _client.close();
}
