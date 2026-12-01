import 'package:iot_home/app/app_routes.dart';
import 'package:iot_home/app/app_theme.dart';
import 'package:iot_home/widgets/app_button.dart';
import 'package:iot_home/widgets/app_text_field.dart';
import 'package:iot_home/widgets/auth_scaffold.dart';
import 'package:material_ui/material_ui.dart';

/// Екран авторизації.
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Вхід до розумного дому',
      subtitle: 'Керуйте пристроями, сценами та показниками з одного екрана.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AppTextField(
            label: 'Email',
            hint: 'you@lpnu.ua',
            icon: Icons.mail_outline,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: AppSpacing.lg),
          const AppTextField(
            label: 'Пароль',
            hint: 'Мінімум 8 символів',
            icon: Icons.lock_outline,
            isPassword: true,
          ),
          const SizedBox(height: AppSpacing.xl),
          AppButton(
            label: 'Увійти',
            icon: Icons.arrow_forward,
            onPressed: () =>
                Navigator.pushReplacementNamed(context, AppRoutes.dashboard),
          ),
          const SizedBox(height: AppSpacing.lg),
          TextButton(
            onPressed: () => Navigator.pushNamed(context, AppRoutes.register),
            child: const Text('Немає акаунту? Зареєструватися'),
          ),
        ],
      ),
    );
  }
}
