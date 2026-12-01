import 'package:iot_home/domain/models/device.dart';

/// Стартові (mock) дані застосунку. Після ЛР3 це лише сід для локального
/// сховища — далі всі зміни йдуть через репозиторій.
abstract final class MockData {
  static const String homeName = 'Квартира, Львів';

  static const List<Metric> metrics = <Metric>[
    Metric(label: 'Температура', value: '21,5', unit: '°C', trend: '+0,3'),
    Metric(label: 'Вологість', value: '48', unit: '%', trend: '-2'),
    Metric(label: 'Споживання', value: '3,2', unit: 'кВт', trend: '+0,4'),
  ];

  static const List<Device> seedDevices = <Device>[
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
}
