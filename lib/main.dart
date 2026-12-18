import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iot_home/app/app_routes.dart';
import 'package:iot_home/app/app_theme.dart';
import 'package:iot_home/app/dependencies.dart';
import 'package:iot_home/domain/models/device.dart';
import 'package:iot_home/domain/models/user.dart';
import 'package:iot_home/logic/auth/auth_cubit.dart';
import 'package:iot_home/logic/devices/devices_cubit.dart';
import 'package:iot_home/logic/telemetry/telemetry_cubit.dart';
import 'package:iot_home/logic/weather/weather_cubit.dart';
import 'package:iot_home/screens/dashboard_screen.dart';
import 'package:iot_home/screens/device_details_screen.dart';
import 'package:iot_home/screens/login_screen.dart';
import 'package:iot_home/screens/profile_screen.dart';
import 'package:iot_home/screens/registration_screen.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final AppDependencies deps = await AppDependencies.create();
  // Автологін: сесія читається з локального сховища, тому працює й офлайн.
  // Це єдиний дозволений виняток ЛР6 — вибір стартового маршруту.
  final User? sessionUser = await deps.authRepository.currentUser();
  runApp(
    IotHomeApp(
      deps: deps,
      initialRoute: sessionUser == null ? AppRoutes.login : AppRoutes.dashboard,
    ),
  );
}

/// Корінь застосунку: DI-контейнер, глобальні кубіти, тема та маршрути.
///
/// Кубіти створюються один раз на життєвий цикл застосунку (singleton)
/// і закриваються автоматично разом із [BlocProvider].
class IotHomeApp extends StatelessWidget {
  const IotHomeApp({
    required this.deps,
    this.initialRoute = AppRoutes.login,
    super.key,
  });

  final AppDependencies deps;
  final String initialRoute;

  @override
  Widget build(BuildContext context) {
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
              child: MaterialApp(
                title: 'Розумний дім',
                debugShowCheckedModeBanner: false,
                theme: AppTheme.light,
                initialRoute: initialRoute,
                routes: <String, WidgetBuilder>{
                  AppRoutes.login: (BuildContext context) =>
                      const LoginScreen(),
                  AppRoutes.register: (BuildContext context) =>
                      const RegistrationScreen(),
                  AppRoutes.dashboard: (BuildContext context) =>
                      const DashboardScreen(),
                  AppRoutes.profile: (BuildContext context) =>
                      const ProfileScreen(),
                  AppRoutes.device: (BuildContext context) =>
                      DeviceDetailsScreen(
                        device:
                            ModalRoute.of(context)!.settings.arguments!
                                as Device,
                      ),
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
