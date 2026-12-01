import 'package:iot_home/app/app_theme.dart';
import 'package:iot_home/app/dependencies.dart';
import 'package:iot_home/domain/models/device.dart';
import 'package:iot_home/widgets/app_button.dart';
import 'package:iot_home/widgets/app_card.dart';
import 'package:iot_home/widgets/device_form_dialog.dart';
import 'package:iot_home/widgets/info_row.dart';
import 'package:material_ui/material_ui.dart';

/// Екран пристрою: редагування та видалення через репозиторій.
class DeviceDetailsScreen extends StatefulWidget {
  const DeviceDetailsScreen({
    required this.deps,
    required this.device,
    super.key,
  });

  final AppDependencies deps;
  final Device device;

  @override
  State<DeviceDetailsScreen> createState() => _DeviceDetailsScreenState();
}

class _DeviceDetailsScreenState extends State<DeviceDetailsScreen> {
  late Device _device = widget.device;
  bool _busy = false;

  Future<void> _edit() async {
    final Device? updated = await showDeviceFormDialog(
      context,
      device: _device,
    );
    if (updated == null) {
      return;
    }
    setState(() => _busy = true);
    await widget.deps.deviceRepository.update(updated);
    if (mounted) {
      setState(() {
        _device = updated;
        _busy = false;
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Пристрій оновлено')));
    }
  }

  Future<void> _delete() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Видалити пристрій?'),
        content: Text('«${_device.name}» буде видалено зі сховища.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Скасувати'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Видалити'),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    setState(() => _busy = true);
    await widget.deps.deviceRepository.remove(_device.id);
    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(_device.name)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          AppCard(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: AppColors.background,
                  child: Icon(
                    Icons.sensors,
                    size: 28,
                    color: _device.isOnline
                        ? AppColors.primary
                        : AppColors.muted,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(_device.name, style: theme.textTheme.titleLarge),
                const SizedBox(height: AppSpacing.xs),
                Text(_device.status, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppCard(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.xs,
            ),
            child: Column(
              children: [
                InfoRow(label: 'Кімната', value: _device.room),
                const Divider(height: 1, color: AppColors.border),
                InfoRow(label: 'Тип', value: _device.kind.label),
                const Divider(height: 1, color: AppColors.border),
                InfoRow(
                  label: 'Зв’язок',
                  value: _device.isOnline ? 'Онлайн' : 'Офлайн',
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          if (_busy)
            const Center(child: CircularProgressIndicator())
          else ...[
            AppButton(
              label: 'Редагувати',
              icon: Icons.edit_outlined,
              onPressed: _edit,
            ),
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: 'Видалити',
              icon: Icons.delete_outline,
              isSecondary: true,
              onPressed: _delete,
            ),
          ],
        ],
      ),
    );
  }
}
