import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iot_home/domain/models/weather_snapshot.dart';
import 'package:iot_home/domain/repositories/weather_repository.dart';
import 'package:iot_home/logic/weather/weather_state.dart';

/// Завантаження погоди через [WeatherRepository].
class WeatherCubit extends Cubit<WeatherState> {
  WeatherCubit({required this.repository}) : super(const WeatherLoading());

  final WeatherRepository repository;

  Future<void> load() async {
    emit(const WeatherLoading());
    try {
      final WeatherSnapshot snapshot = await repository.load();
      emit(WeatherLoaded(snapshot));
    } on WeatherException catch (error) {
      emit(WeatherError(error.message));
    }
  }
}
