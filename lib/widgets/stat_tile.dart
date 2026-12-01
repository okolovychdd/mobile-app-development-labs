import 'package:iot_home/app/app_theme.dart';
import 'package:iot_home/domain/models/device.dart';
import 'package:iot_home/widgets/app_card.dart';
import 'package:material_ui/material_ui.dart';

/// Плитка показника: підпис, значення з одиницею, тренд.
class StatTile extends StatelessWidget {
  const StatTile({required this.metric, super.key});

  final Metric metric;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool isUp = metric.trend.startsWith('+');
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              metric.label,
              maxLines: 1,
              style: theme.textTheme.bodySmall,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(metric.value, style: theme.textTheme.titleLarge),
                const SizedBox(width: AppSpacing.xs),
                Text(metric.unit, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              children: [
                Icon(
                  isUp ? Icons.trending_up : Icons.trending_down,
                  size: 14,
                  color: isUp ? AppColors.success : AppColors.danger,
                ),
                const SizedBox(width: AppSpacing.xs),
                Text(metric.trend, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
