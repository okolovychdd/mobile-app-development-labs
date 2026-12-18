import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iot_home/app/app_theme.dart';
import 'package:iot_home/domain/models/weather_snapshot.dart';
import 'package:iot_home/logic/weather/weather_cubit.dart';
import 'package:iot_home/logic/weather/weather_state.dart';
import 'package:iot_home/widgets/app_card.dart';
import 'package:material_ui/material_ui.dart';

/// Погода з REST API (Open-Meteo). Стани запиту беруться з [WeatherCubit]:
/// loading → індикатор, error → текст із кнопкою повтору, loaded → значення.
/// Якщо дані з кешу — показується відповідна мітка.
class WeatherSummary extends StatelessWidget {
  const WeatherSummary({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WeatherCubit, WeatherState>(
      builder: (BuildContext context, WeatherState state) {
        return switch (state) {
          WeatherLoading() => const AppCard(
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
          ),
          WeatherError() => AppCard(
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
                TextButton(
                  onPressed: () => context.read<WeatherCubit>().load(),
                  child: const Text('Повторити'),
                ),
              ],
            ),
          ),
          WeatherLoaded(:final WeatherSnapshot snapshot) => _Loaded(
            data: snapshot,
          ),
        };
      },
    );
  }
}

class _Loaded extends StatelessWidget {
  const _Loaded({required this.data});

  final WeatherSnapshot data;

  @override
  Widget build(BuildContext context) {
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
                    style: TextStyle(fontSize: 12, color: AppColors.warning),
                  ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Оновити',
            onPressed: () => context.read<WeatherCubit>().load(),
            icon: const Icon(Icons.refresh, size: 18),
          ),
        ],
      ),
    );
  }
}
