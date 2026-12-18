import 'package:iot_home/domain/models/device.dart';

/// Контракт роботи з пристроями (CRUD). Реалізація може бути локальною
/// або через REST API — UI від цього не залежить.
abstract interface class DeviceRepository {
  Future<List<Device>> load();

  Future<List<Device>> add(Device device);

  Future<List<Device>> update(Device device);

  Future<List<Device>> remove(String id);
}
