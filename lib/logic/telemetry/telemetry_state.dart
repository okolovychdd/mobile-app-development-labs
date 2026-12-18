/// Стан телеметрії: значення з MQTT + стан мережі й брокера.
///
/// Незмінний: кожне оновлення створює новий об'єкт через [copyWith].
class TelemetryState {
  const TelemetryState({
    this.value,
    this.online = true,
    this.brokerConnected = false,
    this.updatedAt,
  });

  final double? value;
  final bool online;
  final bool brokerConnected;
  final DateTime? updatedAt;

  TelemetryState copyWith({
    double? value,
    bool? online,
    bool? brokerConnected,
    DateTime? updatedAt,
  }) {
    return TelemetryState(
      value: value ?? this.value,
      online: online ?? this.online,
      brokerConnected: brokerConnected ?? this.brokerConnected,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
