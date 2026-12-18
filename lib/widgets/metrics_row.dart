import 'package:iot_home/app/app_theme.dart';
import 'package:iot_home/domain/models/device.dart';
import 'package:iot_home/widgets/stat_tile.dart';
import 'package:material_ui/material_ui.dart';

/// Показники дому: три плитки в ряд з однаковою версткою на телефоні
/// й планшеті (на вузькому екрані — менший відступ).
class MetricsRow extends StatelessWidget {
  const MetricsRow({required this.metrics, super.key});

  final List<Metric> metrics;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double gap = constraints.maxWidth >= kTabletBreakpoint
            ? AppSpacing.md
            : AppSpacing.sm;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (int i = 0; i < metrics.length; i++) ...[
              if (i > 0) SizedBox(width: gap),
              Expanded(child: StatTile(metric: metrics[i])),
            ],
          ],
        );
      },
    );
  }
}
