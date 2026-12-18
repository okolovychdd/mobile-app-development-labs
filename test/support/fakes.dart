import 'dart:async';

import 'package:iot_home/domain/models/weather_snapshot.dart';
import 'package:iot_home/domain/repositories/weather_repository.dart';
import 'package:iot_home/domain/services/connectivity_monitor.dart';
import 'package:iot_home/domain/services/telemetry_source.dart';

/// Керований стан мережі для тестів (замінює нативний плагін).
class FakeConnectivityMonitor implements ConnectivityMonitor {
  FakeConnectivityMonitor({this.online = true});

  final StreamController<bool> _controller = StreamController<bool>.broadcast();

  /// Поточний стан мережі (публічний, щоб тест міг його змінювати).
  bool online;

  @override
  Future<bool> checkOnline() async => online;

  @override
  Stream<bool> get onStatusChanged => _controller.stream;

  /// Змінює стан мережі так, як це зробив би `connectivity_plus`.
  void emit(bool online) {
    this.online = online;
    _controller.add(online);
  }
}

/// Фейкове джерело телеметрії: значення подаються вручну з тесту.
class FakeTelemetrySource implements TelemetrySource {
  final StreamController<double> _controller =
      StreamController<double>.broadcast();
  bool _connected = false;
  int connectCalls = 0;
  int disposeCalls = 0;

  @override
  Stream<double> get temperatureStream => _controller.stream;

  @override
  bool get isConnected => _connected;

  @override
  Future<void> connect() async {
    connectCalls++;
    _connected = true;
  }

  /// Імітує повідомлення MQTT із розібраним значенням.
  void emit(double value) => _controller.add(value);

  @override
  Future<void> dispose() async {
    disposeCalls++;
    _connected = false;
    if (!_controller.isClosed) {
      await _controller.close();
    }
  }
}

/// Фейкове джерело погоди: повертає заготовлений знімок або кидає помилку.
class FakeWeatherRepository implements WeatherRepository {
  FakeWeatherRepository({this.snapshot, this.error});

  final WeatherSnapshot? snapshot;
  final Object? error;
  int loadCalls = 0;

  @override
  Future<WeatherSnapshot> load() async {
    loadCalls++;
    final WeatherSnapshot? data = snapshot;
    if (data != null) {
      return data;
    }
    throw error ?? const WeatherException('offline');
  }

  @override
  void dispose() {}
}
