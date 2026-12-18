import 'package:iot_home/app/app_theme.dart';
import 'package:iot_home/domain/models/device.dart';
import 'package:iot_home/widgets/app_card.dart';
import 'package:iot_home/widgets/info_row.dart';
import 'package:material_ui/material_ui.dart';

/// Візуальна частина екрана пристрою: аватар + характеристики.
///
/// Винесено в окремий віджет, щоб екран лишався в межах ліміту рядків (ЛР6).
class DeviceOverview extends StatelessWidget {
  const DeviceOverview({required this.device, super.key});

  final Device device;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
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
                  color: device.isOnline ? AppColors.primary : AppColors.muted,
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
            ],
          ),
        ),
      ],
    );
  }
}
