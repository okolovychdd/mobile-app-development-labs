/// Тип пристрою — визначає іконку й підпис.
enum DeviceKind {
  light('Освітлення'),
  climate('Клімат'),
  socket('Розетка'),
  sensor('Датчик'),
  camera('Камера');

  const DeviceKind(this.label);

  final String label;

  static DeviceKind fromName(String name) {
    return DeviceKind.values.firstWhere(
      (DeviceKind kind) => kind.name == name,
      orElse: () => DeviceKind.light,
    );
  }
}

/// Пристрій розумного дому. Незмінна модель.
class Device {
  const Device({
    required this.id,
    required this.name,
    required this.room,
    required this.kind,
    required this.isOnline,
    required this.status,
  });

  factory Device.fromJson(Map<String, Object?> json) {
    return Device(
      id: json['id']! as String,
      name: json['name']! as String,
      room: json['room']! as String,
      kind: DeviceKind.fromName(json['kind']! as String),
      isOnline: json['isOnline']! as bool,
      status: json['status']! as String,
    );
  }

  final String id;
  final String name;
  final String room;
  final DeviceKind kind;
  final bool isOnline;
  final String status;

  Device copyWith({
    String? name,
    String? room,
    DeviceKind? kind,
    bool? isOnline,
    String? status,
  }) {
    return Device(
      id: id,
      name: name ?? this.name,
      room: room ?? this.room,
      kind: kind ?? this.kind,
      isOnline: isOnline ?? this.isOnline,
      status: status ?? this.status,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'name': name,
    'room': room,
    'kind': kind.name,
    'isOnline': isOnline,
    'status': status,
  };

  @override
  bool operator ==(Object other) =>
      other is Device && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(id, name);
}

/// Показник на дашборді.
class Metric {
  const Metric({
    required this.label,
    required this.value,
    required this.unit,
    required this.trend,
  });

  final String label;
  final String value;
  final String unit;
  final String trend;
}
