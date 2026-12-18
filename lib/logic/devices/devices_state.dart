import 'package:iot_home/domain/models/device.dart';

/// Стани списку пристроїв (усі незмінні).
sealed class DevicesState {
  const DevicesState();
}

/// Дані ще не запитані.
class DevicesInitial extends DevicesState {
  const DevicesInitial();
}

/// Виконується операція зі сховищем.
class DevicesLoading extends DevicesState {
  const DevicesLoading();
}

/// Список завантажено.
class DevicesLoaded extends DevicesState {
  const DevicesLoaded(this.devices);

  final List<Device> devices;
}

/// Операція завершилась помилкою.
class DevicesError extends DevicesState {
  const DevicesError(this.message);

  final String message;
}
