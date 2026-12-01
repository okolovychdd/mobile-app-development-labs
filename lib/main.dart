import 'package:iot_home/app/app_routes.dart';
import 'package:iot_home/app/app_theme.dart';
import 'package:iot_home/app/dependencies.dart';
import 'package:iot_home/domain/models/device.dart';
import 'package:iot_home/screens/dashboard_screen.dart';
import 'package:iot_home/screens/device_details_screen.dart';
import 'package:iot_home/screens/login_screen.dart';
import 'package:iot_home/screens/profile_screen.dart';
import 'package:iot_home/screens/registration_screen.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final AppDependencies deps = await AppDependencies.create();
  runApp(IotHomeApp(deps: deps));
}

/// Корінь застосунку: тема, залежності та таблиця маршрутів.
class IotHomeApp extends StatelessWidget {
  const IotHomeApp({required this.deps, super.key});

  final AppDependencies deps;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Розумний дім',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: AppRoutes.login,
      routes: <String, WidgetBuilder>{
        AppRoutes.login: (context) => LoginScreen(deps: deps),
        AppRoutes.register: (context) => RegistrationScreen(deps: deps),
        AppRoutes.dashboard: (context) => DashboardScreen(deps: deps),
        AppRoutes.profile: (context) => ProfileScreen(deps: deps),
        AppRoutes.device: (context) => DeviceDetailsScreen(
          deps: deps,
          device: ModalRoute.of(context)!.settings.arguments! as Device,
        ),
      },
    );
  }
}
