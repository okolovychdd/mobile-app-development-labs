import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iot_home/domain/models/device.dart';
import 'package:iot_home/domain/repositories/device_repository.dart';
import 'package:iot_home/logic/devices/devices_state.dart';

/// CRUD пристроїв через [DeviceRepository].
///
/// UI не викликає репозиторій напряму: віджет надсилає дію, підписується на
/// [DevicesState] і перемальовується.
class DevicesCubit extends Cubit<DevicesState> {
  DevicesCubit({required this.repository}) : super(const DevicesInitial());

  final DeviceRepository repository;

  Future<void> load() async {
    emit(const DevicesLoading());
    try {
      emit(DevicesLoaded(await repository.load()));
    } on Exception {
      emit(const DevicesError('Не вдалось завантажити пристрої'));
    }
  }

  Future<void> add(Device device) => _run(() => repository.add(device));

  Future<void> update(Device device) => _run(() => repository.update(device));

  Future<void> remove(String id) => _run(() => repository.remove(id));

  Future<void> _run(Future<List<Device>> Function() action) async {
    try {
      emit(DevicesLoaded(await action()));
    } on Exception {
      emit(const DevicesError('Не вдалось зберегти зміни'));
    }
  }
}
