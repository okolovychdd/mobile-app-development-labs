import 'package:iot_home/app/app_theme.dart';
import 'package:iot_home/domain/models/device.dart';
import 'package:iot_home/widgets/app_card.dart';
import 'package:material_ui/material_ui.dart';

/// Картка пристрою: іконка, назва, кімната, стан.
class DeviceCard extends StatelessWidget {
  const DeviceCard({required this.device, this.onTap, super.key});

  final Device device;
  final VoidCallback? onTap;

  IconData get _icon => switch (device.kind) {
    DeviceKind.light => Icons.lightbulb_outline,
    DeviceKind.climate => Icons.thermostat_outlined,
    DeviceKind.socket => Icons.power_outlined,
    DeviceKind.sensor => Icons.water_drop_outlined,
    DeviceKind.camera => Icons.videocam_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      padding: EdgeInsets.zero,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        child: Icon(_icon, size: 20, color: AppColors.primary),
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      Icons.circle,
                      size: 8,
                      color: device.isOnline
                          ? AppColors.success
                          : AppColors.muted,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  device.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(device.room, style: theme.textTheme.bodySmall),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  device.status,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
