import 'package:iot_home/domain/models/weather_snapshot.dart';

/// Стани запиту погоди (незмінні).
sealed class WeatherState {
  const WeatherState();
}

/// Запит виконується.
class WeatherLoading extends WeatherState {
  const WeatherLoading();
}

/// Дані отримано (з мережі або з кешу).
class WeatherLoaded extends WeatherState {
  const WeatherLoaded(this.snapshot);

  final WeatherSnapshot snapshot;
}

/// Даних немає навіть у кеші.
class WeatherError extends WeatherState {
  const WeatherError(this.message);

  final String message;
}
