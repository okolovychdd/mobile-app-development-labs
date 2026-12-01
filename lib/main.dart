import 'package:iot_home/app/app_routes.dart';
import 'package:iot_home/app/app_theme.dart';
import 'package:iot_home/data/mock_data.dart';
import 'package:iot_home/screens/dashboard_screen.dart';
import 'package:iot_home/screens/device_details_screen.dart';
import 'package:iot_home/screens/login_screen.dart';
import 'package:iot_home/screens/profile_screen.dart';
import 'package:iot_home/screens/registration_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const IotHomeApp());

/// Корінь застосунку: тема та таблиця маршрутів.
class IotHomeApp extends StatelessWidget {
  const IotHomeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Розумний дім',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: AppRoutes.login,
      routes: <String, WidgetBuilder>{
        AppRoutes.login: (context) => const LoginScreen(),
        AppRoutes.register: (context) => const RegistrationScreen(),
        AppRoutes.dashboard: (context) => const DashboardScreen(),
        AppRoutes.profile: (context) => const ProfileScreen(),
        AppRoutes.device: (context) {
          final Object? arguments = ModalRoute.of(context)!.settings.arguments;
          return DeviceDetailsScreen(
            device: arguments is Device ? arguments : MockData.devices.first,
          );
        },
      },
    );
  }
}
