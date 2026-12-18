import 'package:flutter_test/flutter_test.dart';
import 'package:iot_home/data/repositories/local_auth_repository.dart';
import 'package:iot_home/data/repositories/local_device_repository.dart';
import 'package:iot_home/data/storage/memory_key_value_store.dart';
import 'package:iot_home/domain/models/device.dart';
import 'package:iot_home/domain/models/weather_snapshot.dart';
import 'package:iot_home/domain/repositories/device_repository.dart';
import 'package:iot_home/logic/auth/auth_cubit.dart';
import 'package:iot_home/logic/auth/auth_state.dart';
import 'package:iot_home/logic/devices/devices_cubit.dart';
import 'package:iot_home/logic/devices/devices_state.dart';
import 'package:iot_home/logic/telemetry/telemetry_cubit.dart';
import 'package:iot_home/logic/weather/weather_cubit.dart';
import 'package:iot_home/logic/weather/weather_state.dart';

import 'support/fakes.dart';

/// Репозиторій, що імітує збій сховища.
class _BrokenDevices implements DeviceRepository {
  @override
  Future<List<Device>> load() async => throw Exception('disk error');

  @override
  Future<List<Device>> add(Device device) async => throw Exception('disk');

  @override
  Future<List<Device>> update(Device device) async => throw Exception('disk');

  @override
  Future<List<Device>> remove(String id) async => throw Exception('disk');
}

const Device _lamp = Device(
  id: 'test-1',
  name: 'Тестова лампа',
  room: 'Кухня',
  kind: DeviceKind.light,
  isOnline: true,
  status: 'Увімкнено',
);

void main() {
  group('AuthCubit', () {
    test('офлайн-вхід блокується без звернення до сховища', () async {
      final LocalAuthRepository repo = LocalAuthRepository(
        MemoryKeyValueStore(),
      );
      final FakeConnectivityMonitor network = FakeConnectivityMonitor(
        online: false,
      );
      final AuthCubit cubit = AuthCubit(
        repository: repo,
        connectivity: network,
      );

      final bool ok = await cubit.signIn(
        email: 'mk@lpnu.ua',
        password: 'secret123',
      );

      expect(ok, isFalse);
      expect(cubit.state, isA<AuthFailure>());
      expect(await repo.currentUser(), isNull);
    });

    test('реєстрація дає AuthSignedIn, вихід — AuthIdle', () async {
      final AuthCubit cubit = AuthCubit(
        repository: LocalAuthRepository(MemoryKeyValueStore()),
        connectivity: FakeConnectivityMonitor(),
      );

      await cubit.signUp(
        name: 'Михайло Околович',
        email: 'mk@lpnu.ua',
        password: 'secret123',
      );
      expect(cubit.state, isA<AuthSignedIn>());

      await cubit.signOut();
      expect(cubit.state, isA<AuthIdle>());
    });
  });

  group('DevicesCubit', () {
    test('load/add перемальовують стан реактивно', () async {
      final DevicesCubit cubit = DevicesCubit(
        repository: LocalDeviceRepository(MemoryKeyValueStore()),
      );

      await cubit.load();
      final DevicesLoaded loaded = cubit.state as DevicesLoaded;
      expect(loaded.devices, hasLength(6));

      await cubit.add(_lamp);
      expect((cubit.state as DevicesLoaded).devices, hasLength(7));
    });

    test('збій сховища → DevicesError, а не виняток', () async {
      final DevicesCubit cubit = DevicesCubit(repository: _BrokenDevices());

      await cubit.load();

      expect(cubit.state, isA<DevicesError>());
    });
  });

  group('WeatherCubit', () {
    test('успіх → WeatherLoaded', () async {
      final WeatherCubit cubit = WeatherCubit(
        repository: FakeWeatherRepository(
          snapshot: WeatherSnapshot(
            temperature: 3,
            humidity: 60,
            observedAt: DateTime(2026, 12, 18, 12),
          ),
        ),
      );

      await cubit.load();

      expect(cubit.state, isA<WeatherLoaded>());
    });

    test('помилка → WeatherError', () async {
      final WeatherCubit cubit = WeatherCubit(
        repository: FakeWeatherRepository(),
      );

      await cubit.load();

      expect(cubit.state, isA<WeatherError>());
    });
  });

  group('TelemetryCubit', () {
    test('значення MQTT і стан мережі потрапляють у стан', () async {
      final FakeTelemetrySource source = FakeTelemetrySource();
      final FakeConnectivityMonitor network = FakeConnectivityMonitor();
      final TelemetryCubit cubit = TelemetryCubit(
        source: source,
        monitor: network,
      );
      await Future<void>.delayed(Duration.zero);

      source.emit(21.5);
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.value, 21.5);
      expect(cubit.state.brokerConnected, isTrue);

      network.emit(false);
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.online, isFalse);

      await cubit.close();
      expect(source.disposeCalls, 1);
    });
  });
}
