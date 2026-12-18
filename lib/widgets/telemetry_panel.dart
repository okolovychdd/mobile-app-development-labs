import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iot_home/app/app_theme.dart';
import 'package:iot_home/logic/telemetry/telemetry_cubit.dart';
import 'package:iot_home/logic/telemetry/telemetry_state.dart';
import 'package:iot_home/widgets/offline_banner.dart';
import 'package:iot_home/widgets/temperature_card.dart';
import 'package:material_ui/material_ui.dart';

/// Панель телеметрії: плашка стану мережі + живі дані з MQTT.
///
/// StatelessWidget: підписки на потоки живуть у [TelemetryCubit],
/// віджет лише рендерить [TelemetryState].
class TelemetryPanel extends StatelessWidget {
  const TelemetryPanel({super.key});

  TelemetryStatus _status(TelemetryState state) {
    if (!state.online) {
      return TelemetryStatus.offline;
    }
    if (!state.brokerConnected) {
      return TelemetryStatus.connecting;
    }
    return state.value == null ? TelemetryStatus.waiting : TelemetryStatus.live;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TelemetryCubit, TelemetryState>(
      builder: (BuildContext context, TelemetryState state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            OfflineBanner(visible: !state.online),
            const SizedBox(height: AppSpacing.lg),
            TemperatureCard(
              value: state.value,
              status: _status(state),
              updatedAt: state.updatedAt,
            ),
          ],
        );
      },
    );
  }
}
