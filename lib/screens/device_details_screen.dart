import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iot_home/app/app_theme.dart';
import 'package:iot_home/domain/models/device.dart';
import 'package:iot_home/logic/devices/devices_cubit.dart';
import 'package:iot_home/logic/devices/devices_state.dart';
import 'package:iot_home/widgets/app_button.dart';
import 'package:iot_home/widgets/device_form_dialog.dart';
import 'package:iot_home/widgets/device_overview.dart';
import 'package:material_ui/material_ui.dart';

/// Екран пристрою. Дані читаються зі стану [DevicesCubit], тому після
/// редагування чи видалення екран оновлюється реактивно, без setState.
class DeviceDetailsScreen extends StatelessWidget {
  const DeviceDetailsScreen({required this.device, super.key});

  final Device device;

  Device? _find(DevicesState state) {
    if (state is! DevicesLoaded) {
      return null;
    }
    for (final Device item in state.devices) {
      if (item.id == device.id) {
        return item;
      }
    }
    return null;
  }

  Future<void> _edit(BuildContext context, Device current) async {
    final Device? updated = await showDeviceFormDialog(
      context,
      device: current,
    );
    if (updated == null || !context.mounted) {
      return;
    }
    await context.read<DevicesCubit>().update(updated);
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Пристрій оновлено')));
    }
  }

  Future<void> _delete(BuildContext context, Device current) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Видалити пристрій?'),
        content: Text('«${current.name}» буде видалено зі сховища.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Скасувати'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Видалити'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) {
      return;
    }
    await context.read<DevicesCubit>().remove(current.id);
    if (context.mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DevicesCubit, DevicesState>(
      builder: (BuildContext context, DevicesState state) {
        final Device? current = _find(state);
        if (current == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Пристрій')),
            body: const Center(child: Text('Пристрій не знайдено')),
          );
        }
        return Scaffold(
          appBar: AppBar(title: Text(current.name)),
          body: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              DeviceOverview(device: current),
              const SizedBox(height: AppSpacing.xl),
              if (state is DevicesLoading)
                const Center(child: CircularProgressIndicator())
              else ...[
                AppButton(
                  label: 'Редагувати',
                  icon: Icons.edit_outlined,
                  onPressed: () => _edit(context, current),
                ),
                const SizedBox(height: AppSpacing.md),
                AppButton(
                  label: 'Видалити',
                  icon: Icons.delete_outline,
                  isSecondary: true,
                  onPressed: () => _delete(context, current),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
