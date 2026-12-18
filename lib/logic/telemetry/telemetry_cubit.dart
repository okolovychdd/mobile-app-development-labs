import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iot_home/domain/services/connectivity_monitor.dart';
import 'package:iot_home/domain/services/telemetry_source.dart';
import 'package:iot_home/logic/telemetry/telemetry_state.dart';

/// Керує підписками на потоки MQTT та стану мережі.
///
/// Підписки створюються в конструкторі й скасовуються в [close]:
/// це виключає витоки пам'яті (вимога ЛР4, тепер — на рівні логіки, не UI).
class TelemetryCubit extends Cubit<TelemetryState> {
  TelemetryCubit({required this.source, required this.monitor})
    : super(const TelemetryState()) {
    unawaited(_init());
  }

  final TelemetrySource source;
  final ConnectivityMonitor monitor;
  StreamSubscription<bool>? _networkSub;
  StreamSubscription<double>? _telemetrySub;

  Future<void> _init() async {
    final bool online = await monitor.checkOnline();
    _networkSub = monitor.onStatusChanged.listen(_onNetwork);
    _telemetrySub = source.temperatureStream.listen(_onValue);
    if (online) {
      await source.connect();
      if (!isClosed) {
        emit(state.copyWith(brokerConnected: source.isConnected));
      }
    } else {
      emit(state.copyWith(online: false));
    }
  }

  void _onNetwork(bool online) {
    emit(state.copyWith(online: online));
    if (online) {
      unawaited(source.connect());
      if (!isClosed) {
        emit(state.copyWith(brokerConnected: source.isConnected));
      }
    }
  }

  void _onValue(double value) {
    emit(
      state.copyWith(
        value: value,
        brokerConnected: true,
        updatedAt: DateTime.now(),
      ),
    );
  }

  @override
  Future<void> close() async {
    await _networkSub?.cancel();
    await _telemetrySub?.cancel();
    await source.dispose();
    return super.close();
  }
}
