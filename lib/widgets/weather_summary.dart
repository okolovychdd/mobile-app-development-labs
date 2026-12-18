import 'package:iot_home/app/app_theme.dart';
import 'package:iot_home/domain/models/weather_snapshot.dart';
import 'package:iot_home/domain/repositories/weather_repository.dart';
import 'package:iot_home/widgets/app_card.dart';
import 'package:material_ui/material_ui.dart';

/// Погода з REST API (Open-Meteo) через [FutureBuilder].
///
/// Три стани запиту: завантаження → індикатор, успіх → значення, помилка →
/// текст із кнопкою повтору. Якщо дані з кешу, показується відповідна мітка.
class WeatherSummary extends StatefulWidget {
  const WeatherSummary({required this.repository, super.key});

  final WeatherRepository repository;

  @override
  State<WeatherSummary> createState() => _WeatherSummaryState();
}

class _WeatherSummaryState extends State<WeatherSummary> {
  late Future<WeatherSnapshot> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.repository.load();
  }

  void _reload() {
    setState(() => _future = widget.repository.load());
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<WeatherSnapshot>(
      future: _future,
      builder: (BuildContext context, AsyncSnapshot<WeatherSnapshot> snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const AppCard(
            child: Row(
              children: [
                SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                SizedBox(width: AppSpacing.md),
                Expanded(child: Text('Завантаження погоди…')),
              ],
            ),
          );
        }
        if (snap.hasError) {
          return AppCard(
            child: Row(
              children: [
                const Icon(Icons.cloud_off, color: AppColors.danger),
                const SizedBox(width: AppSpacing.md),
                const Expanded(
                  child: Text(
                    'Погода недоступна',
                    style: TextStyle(color: AppColors.danger),
                  ),
                ),
                TextButton(onPressed: _reload, child: const Text('Повторити')),
              ],
            ),
          );
        }
        final WeatherSnapshot data = snap.requireData;
        return AppCard(
          child: Row(
            children: [
              Icon(
                data.isFromCache ? Icons.cloud_queue : Icons.cloud_done,
                color: data.isFromCache ? AppColors.warning : AppColors.success,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Погода на вулиці',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${data.temperatureLabel} · вологість '
                      '${data.humidity.toStringAsFixed(0)} %',
                      style: const TextStyle(fontSize: 13),
                    ),
                    if (data.isFromCache)
                      const Text(
                        'з кешу — мережа недоступна',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.warning,
                        ),
                      ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Оновити',
                onPressed: _reload,
                icon: const Icon(Icons.refresh, size: 18),
              ),
            ],
          ),
        );
      },
    );
  }
}
