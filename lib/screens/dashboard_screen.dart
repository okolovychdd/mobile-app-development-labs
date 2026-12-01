import 'package:iot_home/app/app_routes.dart';
import 'package:iot_home/app/app_theme.dart';
import 'package:iot_home/data/mock_data.dart';
import 'package:iot_home/widgets/device_grid.dart';
import 'package:iot_home/widgets/section_header.dart';
import 'package:iot_home/widgets/stat_tile.dart';
import 'package:material_ui/material_ui.dart';

/// Головний екран: показники дому та сітка пристроїв.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        titleSpacing: AppSpacing.lg,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Вітаємо, Михайле', style: theme.textTheme.titleMedium),
            Text(MockData.homeName, style: theme.textTheme.bodySmall),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Профіль',
            onPressed: () => Navigator.pushNamed(context, AppRoutes.profile),
            icon: const CircleAvatar(
              radius: 16,
              child: Text('М', style: TextStyle(fontSize: 13)),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          const _MetricsRow(metrics: MockData.metrics),
          const SizedBox(height: AppSpacing.xl),
          const SectionHeader(title: 'Пристрої', actionLabel: 'Усі'),
          const SizedBox(height: AppSpacing.sm),
          DeviceGrid(
            devices: MockData.devices,
            onSelect: (device) => Navigator.pushNamed(
              context,
              AppRoutes.device,
              arguments: device,
            ),
          ),
        ],
      ),
    );
  }
}

/// Показники дому: три рівні плитки в ряд — однакова верстка для
/// телефона й планшета, лише відступ між ними менший на вузькому екрані.
class _MetricsRow extends StatelessWidget {
  const _MetricsRow({required this.metrics});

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
