import 'package:iot_home/app/app_theme.dart';
import 'package:iot_home/widgets/app_card.dart';
import 'package:material_ui/material_ui.dart';

/// Стан MQTT-каналу для відображення на картці.
enum TelemetryStatus { connecting, live, waiting, offline }

/// Картка живого показника з MQTT-топіка `sensor/temperature`.
///
/// Віджет не знає ні про брокер, ні про підписки — він лише рендерить
/// передане значення та стан каналу.
class TemperatureCard extends StatelessWidget {
  const TemperatureCard({
    required this.value,
    required this.status,
    this.updatedAt,
    super.key,
  });

  final double? value;
  final TelemetryStatus status;
  final DateTime? updatedAt;

  @override
  Widget build(BuildContext context) {
    final (String label, Color tone) = switch (status) {
      TelemetryStatus.connecting => (
        'Підключення до брокера…',
        AppColors.warning,
      ),
      TelemetryStatus.live => (
        'Дані надходять у реальному часі',
        AppColors.success,
      ),
      TelemetryStatus.waiting => ('Очікування повідомлень', AppColors.muted),
      TelemetryStatus.offline => (
        'Офлайн: показано останнє значення',
        AppColors.danger,
      ),
    };

    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Температура (MQTT)',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  value == null ? '—' : '${value!.toStringAsFixed(1)} °C',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(label, style: TextStyle(fontSize: 12, color: tone)),
                if (updatedAt != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Оновлено: ${_formatTime(updatedAt!)}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Icon(Icons.thermostat_rounded, color: tone, size: 28),
        ],
      ),
    );
  }

  String _formatTime(DateTime moment) {
    String two(int value) => value.toString().padLeft(2, '0');
    return '${two(moment.hour)}:${two(moment.minute)}:${two(moment.second)}';
  }
}
