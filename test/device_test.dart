import 'package:flutter_test/flutter_test.dart';

import 'package:iot_home/data/repositories/local_device_repository.dart';
import 'package:iot_home/data/storage/memory_key_value_store.dart';
import 'package:iot_home/domain/models/device.dart';

const Device created = Device(
  id: 'x1',
  name: 'Нова лампа',
  room: 'Кухня',
  kind: DeviceKind.light,
  isOnline: true,
  status: 'Вимкнено',
);

void main() {
  test('перше завантаження сідить пристрої з mock-даних', () async {
    final repo = LocalDeviceRepository(MemoryKeyValueStore());
    expect((await repo.load()).length, 6);
  });

  test('CRUD: додати, змінити, видалити', () async {
    final repo = LocalDeviceRepository(MemoryKeyValueStore());
    await repo.load();

    final List<Device> withNew = await repo.add(created);
    expect(withNew.length, 7);

    final List<Device> updated = await repo.update(
      created.copyWith(name: 'Лампа 2', isOnline: false),
    );
    final Device found = updated.firstWhere((Device d) => d.id == 'x1');
    expect(found.name, 'Лампа 2');
    expect(found.isOnline, isFalse);

    final List<Device> removed = await repo.remove('x1');
    expect(removed.length, 6);
    expect(removed.any((Device d) => d.id == 'x1'), isFalse);
  });

  test('дані зберігаються між запусками (те саме сховище)', () async {
    final MemoryKeyValueStore store = MemoryKeyValueStore();
    await LocalDeviceRepository(store).add(created);

    final LocalDeviceRepository afterRestart = LocalDeviceRepository(store);
    final List<Device> items = await afterRestart.load();
    expect(items.any((Device d) => d.id == 'x1'), isTrue);
  });
}
