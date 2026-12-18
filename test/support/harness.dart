import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iot_home/app/app_theme.dart';
import 'package:iot_home/app/dependencies.dart';
import 'package:iot_home/logic/auth/auth_cubit.dart';
import 'package:iot_home/logic/devices/devices_cubit.dart';
import 'package:iot_home/logic/telemetry/telemetry_cubit.dart';
import 'package:iot_home/logic/weather/weather_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// Обгортка для widget-тестів: піднімає ті самі провайдери, що й застосунок.
///
/// Кубити створюються з тестовими залежностями (фейки), тому нативні
/// плагіни та мережа у тестах не задіюються.
Widget wrapScreens(AppDependencies deps, Widget child) {
  return RepositoryProvider<AppDependencies>.value(
    value: deps,
    child: BlocProvider<AuthCubit>(
      create: (BuildContext context) => AuthCubit(
        repository: deps.authRepository,
        connectivity: deps.connectivityMonitor,
      )..restore(),
      child: BlocProvider<DevicesCubit>(
        create: (BuildContext context) =>
            DevicesCubit(repository: deps.deviceRepository)..load(),
        child: BlocProvider<WeatherCubit>(
          create: (BuildContext context) =>
              WeatherCubit(repository: deps.weatherRepository)..load(),
          child: BlocProvider<TelemetryCubit>(
            create: (BuildContext context) => TelemetryCubit(
              source: deps.telemetrySource,
              monitor: deps.connectivityMonitor,
            ),
            child: MaterialApp(theme: AppTheme.light, home: child),
          ),
        ),
      ),
    ),
  );
}
