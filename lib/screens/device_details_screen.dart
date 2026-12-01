import 'package:iot_home/app/app_theme.dart';
import 'package:iot_home/data/mock_data.dart';
import 'package:iot_home/widgets/app_button.dart';
import 'package:iot_home/widgets/app_card.dart';
import 'package:iot_home/widgets/info_row.dart';
import 'package:material_ui/material_ui.dart';

/// Екран пристрою: стан, параметри, демонстраційна дія.
class DeviceDetailsScreen extends StatelessWidget {
  const DeviceDetailsScreen({required this.device, super.key});

  final Device device;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(device.name)),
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
                    color: device.isOnline
                        ? AppColors.primary
                        : AppColors.muted,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(device.name, style: theme.textTheme.titleLarge),
                const SizedBox(height: AppSpacing.xs),
                Text(device.status, style: theme.textTheme.bodySmall),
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
                InfoRow(label: 'Кімната', value: device.room),
                const Divider(height: 1, color: AppColors.border),
                InfoRow(label: 'Тип', value: device.kind.label),
                const Divider(height: 1, color: AppColors.border),
                InfoRow(
                  label: 'Зв’язок',
                  value: device.isOnline ? 'Онлайн' : 'Офлайн',
                ),
                const Divider(height: 1, color: AppColors.border),
                const InfoRow(label: 'Протокол', value: 'MQTT · Wi-Fi'),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          AppButton(
            label: 'Керувати',
            icon: Icons.tune,
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Демо-режим: бізнес-логіки немає'),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
