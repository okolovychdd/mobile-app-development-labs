import 'dart:convert';

import 'package:iot_home/data/mock_data.dart';
import 'package:iot_home/data/storage/key_value_store.dart';
import 'package:iot_home/domain/models/device.dart';
import 'package:iot_home/domain/repositories/device_repository.dart';

/// Локальний CRUD пристроїв поверх [KeyValueStore].
class LocalDeviceRepository implements DeviceRepository {
  LocalDeviceRepository(this._store);

  static const String _key = 'home_devices';

  final KeyValueStore _store;

  @override
  Future<List<Device>> load() async {
    final String? raw = await _store.read(_key);
    if (raw == null || raw.isEmpty) {
      const List<Device> seed = MockData.seedDevices;
      await _save(seed);
      return seed;
    }
    final List<Object?> list = jsonDecode(raw) as List<Object?>;
    return list
        .map(
          (Object? e) => Device.fromJson((e! as Map<Object?, Object?>).cast()),
        )
        .toList();
  }

  @override
  Future<List<Device>> add(Device device) async {
    final List<Device> next = <Device>[...await load(), device];
    await _save(next);
    return next;
  }

  @override
  Future<List<Device>> update(Device device) async {
    final List<Device> next = (await load())
        .map((Device item) => item.id == device.id ? device : item)
        .toList();
    await _save(next);
    return next;
  }

  @override
  Future<List<Device>> remove(String id) async {
    final List<Device> next = (await load())
        .where((Device item) => item.id != id)
        .toList();
    await _save(next);
    return next;
  }

  Future<void> _save(List<Device> items) {
    final String raw = jsonEncode(
      items.map((Device device) => device.toJson()).toList(),
    );
    return _store.write(_key, raw);
  }
}
