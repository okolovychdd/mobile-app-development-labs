/// Мок-дані: бізнес-логіки немає, усе статичне (вимога ЛР2).
library;

/// Один пристрій розумного дому.
class Device {
  const Device({
    required this.id,
    required this.name,
    required this.room,
    required this.kind,
    required this.isOnline,
    required this.status,
  });

  final String id;
  final String name;
  final String room;
  final DeviceKind kind;
  final bool isOnline;
  final String status;
}

/// Тип пристрою — визначає іконку й підпис.
enum DeviceKind {
  light('Освітлення'),
  climate('Клімат'),
  socket('Розетка'),
  sensor('Датчик'),
  camera('Камера');

  const DeviceKind(this.label);

  final String label;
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

abstract final class MockData {
  static const String userName = 'Михайло Околович';
  static const String userEmail = 'mk.okolovych@lpnu.ua';
  static const String homeName = 'Квартира, Львів';

  static const List<Metric> metrics = [
    Metric(label: 'Температура', value: '21,5', unit: '°C', trend: '+0,3'),
    Metric(label: 'Вологість', value: '48', unit: '%', trend: '-2'),
    Metric(label: 'Споживання', value: '3,2', unit: 'кВт', trend: '+0,4'),
  ];

  static const List<Device> devices = [
    Device(
      id: 'd1',
      name: 'Стельова лампа',
      room: 'Вітальня',
      kind: DeviceKind.light,
      isOnline: true,
      status: 'Увімкнено · 60%',
    ),
    Device(
      id: 'd2',
      name: 'Термостат',
      room: 'Вітальня',
      kind: DeviceKind.climate,
      isOnline: true,
      status: '21,5 °C · Авто',
    ),
    Device(
      id: 'd3',
      name: 'Розумна розетка',
      room: 'Кухня',
      kind: DeviceKind.socket,
      isOnline: true,
      status: 'Вимкнено',
    ),
    Device(
      id: 'd4',
      name: 'Датчик вологи',
      room: 'Ванна',
      kind: DeviceKind.sensor,
      isOnline: false,
      status: 'Немає зв’язку',
    ),
    Device(
      id: 'd5',
      name: 'Камера входу',
      room: 'Передпокій',
      kind: DeviceKind.camera,
      isOnline: true,
      status: 'Запис · 1080p',
    ),
    Device(
      id: 'd6',
      name: 'Кондиціонер',
      room: 'Спальня',
      kind: DeviceKind.climate,
      isOnline: true,
      status: 'Охолодження · 23 °C',
    ),
  ];

  static Device deviceById(String id) {
    return devices.firstWhere(
      (device) => device.id == id,
      orElse: () => devices.first,
    );
  }
}
