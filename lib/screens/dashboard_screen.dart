import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iot_home/app/app_routes.dart';
import 'package:iot_home/app/app_theme.dart';
import 'package:iot_home/data/mock_data.dart';
import 'package:iot_home/domain/models/device.dart';
import 'package:iot_home/logic/auth/auth_cubit.dart';
import 'package:iot_home/logic/auth/auth_state.dart';
import 'package:iot_home/logic/devices/devices_cubit.dart';
import 'package:iot_home/logic/devices/devices_state.dart';
import 'package:iot_home/widgets/device_form_dialog.dart';
import 'package:iot_home/widgets/device_grid.dart';
import 'package:iot_home/widgets/flashlight_easter_egg.dart';
import 'package:iot_home/widgets/metrics_row.dart';
import 'package:iot_home/widgets/section_header.dart';
import 'package:iot_home/widgets/telemetry_panel.dart';
import 'package:iot_home/widgets/weather_summary.dart';
import 'package:material_ui/material_ui.dart';

/// Головний екран. StatelessWidget: усі дані й операції — через кубіти,
/// віджет лише рендерить поточний стан (Unidirectional Data Flow).
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  Future<void> _create(BuildContext context) async {
    final Device? created = await showDeviceFormDialog(context);
    if (created == null || !context.mounted) {
      return;
    }
    await context.read<DevicesCubit>().add(created);
  }

  Future<void> _open(BuildContext context, Device device) async {
    await Navigator.pushNamed(context, AppRoutes.device, arguments: device);
    if (context.mounted) {
      await context.read<DevicesCubit>().load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        titleSpacing: AppSpacing.lg,
        title: BlocBuilder<AuthCubit, AuthState>(
          builder: (BuildContext context, AuthState state) {
            final String greeting = state is AuthSignedIn
                ? 'Вітаємо, ${state.user.name.split(' ').first}'
                : 'Вітаємо';
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(greeting, style: theme.textTheme.titleMedium),
                Text(MockData.homeName, style: theme.textTheme.bodySmall),
              ],
            );
          },
        ),
        actions: [
          BlocBuilder<DevicesCubit, DevicesState>(
            builder: (BuildContext context, DevicesState state) => IconButton(
              tooltip: 'Оновити',
              onPressed: state is DevicesLoading
                  ? null
                  : () => context.read<DevicesCubit>().load(),
              icon: const Icon(Icons.refresh),
            ),
          ),
          // Довге натискання на аватар — секретна дія (ЛР7): ліхтарик.
          GestureDetector(
            onTap: () => Navigator.pushNamed(context, AppRoutes.profile),
            child: const FlashlightEasterEgg(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.sm),
                child: CircleAvatar(
                  radius: 16,
                  child: Text('М', style: TextStyle(fontSize: 13)),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _create(context),
        icon: const Icon(Icons.add),
        label: const Text('Пристрій'),
      ),
      body: BlocBuilder<DevicesCubit, DevicesState>(
        builder: (BuildContext context, DevicesState state) {
          final bool loading =
              state is DevicesInitial || state is DevicesLoading;
          final List<Device> devices = state is DevicesLoaded
              ? state.devices
              : const <Device>[];
          final String? error = state is DevicesError ? state.message : null;
          if (loading && devices.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          return RefreshIndicator(
            onRefresh: () => context.read<DevicesCubit>().load(),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                const TelemetryPanel(),
                const SizedBox(height: AppSpacing.md),
                const WeatherSummary(),
                const SizedBox(height: AppSpacing.xl),
                const MetricsRow(metrics: MockData.metrics),
                const SizedBox(height: AppSpacing.xl),
                SectionHeader(title: 'Пристрої (${devices.length})'),
                const SizedBox(height: AppSpacing.sm),
                if (error != null)
                  Text(error, style: const TextStyle(color: AppColors.danger)),
                DeviceGrid(
                  devices: devices,
                  onSelect: (Device device) => _open(context, device),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
