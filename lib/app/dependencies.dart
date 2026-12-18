import 'package:iot_home/data/repositories/http_weather_repository.dart';
import 'package:iot_home/data/repositories/local_auth_repository.dart';
import 'package:iot_home/data/repositories/local_device_repository.dart';
import 'package:iot_home/data/services/connectivity_plus_monitor.dart';
import 'package:iot_home/data/services/mqtt_telemetry_source.dart';
import 'package:iot_home/data/storage/key_value_store.dart';
import 'package:iot_home/data/storage/prefs_key_value_store.dart';
import 'package:iot_home/domain/repositories/auth_repository.dart';
import 'package:iot_home/domain/repositories/device_repository.dart';
import 'package:iot_home/domain/repositories/weather_repository.dart';
import 'package:iot_home/domain/services/connectivity_monitor.dart';
import 'package:iot_home/domain/services/telemetry_source.dart';

/// Точка збирання залежностей: екрани отримують абстракції, а не конкретні
/// реалізації сховища, мережі чи MQTT (Dependency Inversion).
class AppDependencies {
  AppDependencies({
    required this.authRepository,
    required this.deviceRepository,
    required this.connectivityMonitor,
    required this.telemetrySource,
    required this.weatherRepository,
  });

  /// Створює залежності робочої конфігурації.
  ///
  /// [connectivityMonitor] і [telemetrySource] можна підмінити у тестах:
  /// плагіни нативні, тому в unit-тестах вони замінюються фейками.
  static Future<AppDependencies> create({
    ConnectivityMonitor? connectivityMonitor,
    TelemetrySource? telemetrySource,
    WeatherRepository? weatherRepository,
  }) async {
    final KeyValueStore store = await PrefsKeyValueStore.create();
    return AppDependencies(
      authRepository: LocalAuthRepository(store),
      deviceRepository: LocalDeviceRepository(store),
      connectivityMonitor: connectivityMonitor ?? ConnectivityPlusMonitor(),
      telemetrySource: telemetrySource ?? MqttTelemetrySource(),
      weatherRepository:
          weatherRepository ?? HttpWeatherRepository(store: store),
    );
  }

  /// Конфігурація для тестів: довільне сховище та підмінені сервіси.
  factory AppDependencies.withStore(
    KeyValueStore store, {
    required ConnectivityMonitor connectivityMonitor,
    required TelemetrySource telemetrySource,
    required WeatherRepository weatherRepository,
  }) {
    return AppDependencies(
      authRepository: LocalAuthRepository(store),
      deviceRepository: LocalDeviceRepository(store),
      connectivityMonitor: connectivityMonitor,
      telemetrySource: telemetrySource,
      weatherRepository: weatherRepository,
    );
  }

  final AuthRepository authRepository;
  final DeviceRepository deviceRepository;
  final ConnectivityMonitor connectivityMonitor;
  final TelemetrySource telemetrySource;
  final WeatherRepository weatherRepository;
}
