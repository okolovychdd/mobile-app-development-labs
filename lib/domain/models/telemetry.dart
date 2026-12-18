/// Показник, отриманий від IoT-пристрою через MQTT.
///
/// Об'єкт незмінний (immutable): значення приходить із мережі та
/// відображається на UI, тому після створення не модифікується.
class Telemetry {
  const Telemetry({
    required this.value,
    required this.unit,
    required this.topic,
  });

  /// Розбирає payload повідомлення MQTT.
  ///
  /// Приймає як «23.5», так і JSON вигляду `{"value": 23.5}`.
  /// Повертає `null`, якщо дані некоректні — виклик не кидає винятків,
  /// щоб одне зіпсоване повідомлення не зупиняло потік.
  static Telemetry? tryParse(String payload, {required String topic}) {
    final String raw = payload.trim();
    if (raw.isEmpty) {
      return null;
    }
    final String? candidate = raw.startsWith('{')
        ? _extractJsonValue(raw)
        : raw.replaceAll(',', '.');
    if (candidate == null) {
      return null;
    }
    final double? parsed = double.tryParse(candidate);
    if (parsed == null || parsed.isNaN || parsed.isInfinite) {
      return null;
    }
    return Telemetry(value: parsed, unit: '°C', topic: topic);
  }

  static String? _extractJsonValue(String raw) {
    final RegExpMatch? match = RegExp(r'"value"\s*:\s*(-?\d+(?:[.,]\d+)?)')
        .firstMatch(raw);
    return match?.group(1)?.replaceAll(',', '.');
  }

  final double value;
  final String unit;
  final String topic;

  String get formatted => '${value.toStringAsFixed(1)} $unit';
}
