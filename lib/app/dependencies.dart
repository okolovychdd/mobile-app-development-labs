import 'package:iot_home/data/repositories/local_auth_repository.dart';
import 'package:iot_home/data/repositories/local_device_repository.dart';
import 'package:iot_home/data/storage/key_value_store.dart';
import 'package:iot_home/data/storage/prefs_key_value_store.dart';
import 'package:iot_home/domain/repositories/auth_repository.dart';
import 'package:iot_home/domain/repositories/device_repository.dart';

/// Точка збирання залежностей: екрани отримують абстракції, а не конкретні
/// реалізації сховища (Dependency Inversion).
class AppDependencies {
  AppDependencies({
    required this.authRepository,
    required this.deviceRepository,
  });

  /// Робоча конфігурація: SharedPreferences.
  static Future<AppDependencies> create() async {
    final KeyValueStore store = await PrefsKeyValueStore.create();
    return AppDependencies(
      authRepository: LocalAuthRepository(store),
      deviceRepository: LocalDeviceRepository(store),
    );
  }

  /// Конфігурація для тестів: будь-яке сховище (напр. MemoryKeyValueStore).
  factory AppDependencies.withStore(KeyValueStore store) {
    return AppDependencies(
      authRepository: LocalAuthRepository(store),
      deviceRepository: LocalDeviceRepository(store),
    );
  }

  final AuthRepository authRepository;
  final DeviceRepository deviceRepository;
}
