/// Знімок погоди для «розумного дому» (Open-Meteo, поточна година).
///
/// Незмінний: після створення не модифікується, зміна стану — лише через
/// [copyWith], що повертає новий об'єкт.
class WeatherSnapshot {
  const WeatherSnapshot({
    required this.temperature,
    required this.humidity,
    required this.observedAt,
    this.isFromCache = false,
  });

  /// Розбирає відповідь Open-Meteo: дані лежать у блоці `current`.
  factory WeatherSnapshot.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> current =
        (json['current'] as Map<String, dynamic>?) ?? json;
    final num? temperature = current['temperature_2m'] as num?;
    if (temperature == null) {
      throw const FormatException('У відповіді немає temperature_2m');
    }
    return WeatherSnapshot(
      temperature: temperature.toDouble(),
      humidity: (current['relative_humidity_2m'] as num?)?.toDouble() ?? 0,
      observedAt: DateTime.tryParse('${current['time']}') ?? DateTime.now(),
    );
  }

  final double temperature;
  final double humidity;
  final DateTime observedAt;
  final bool isFromCache;

  String get temperatureLabel => '${temperature.toStringAsFixed(1)} °C';

  Map<String, dynamic> toJson() => <String, dynamic>{
    'current': <String, dynamic>{
      'temperature_2m': temperature,
      'relative_humidity_2m': humidity,
      'time': observedAt.toIso8601String(),
    },
  };

  WeatherSnapshot copyWith({bool? isFromCache}) => WeatherSnapshot(
    temperature: temperature,
    humidity: humidity,
    observedAt: observedAt,
    isFromCache: isFromCache ?? this.isFromCache,
  );
}
