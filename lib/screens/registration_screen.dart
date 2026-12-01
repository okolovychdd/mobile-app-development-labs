import 'package:iot_home/app/app_routes.dart';
import 'package:iot_home/app/app_theme.dart';
import 'package:iot_home/widgets/app_button.dart';
import 'package:iot_home/widgets/app_text_field.dart';
import 'package:iot_home/widgets/auth_scaffold.dart';
import 'package:material_ui/material_ui.dart';

/// Екран реєстрації нового користувача.
class RegistrationScreen extends StatelessWidget {
  const RegistrationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Створення акаунту',
      subtitle: 'Підключіть свій дім і додайте перші пристрої.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AppTextField(
            label: 'Ім’я та прізвище',
            hint: 'Михайло Околович',
            icon: Icons.person_outline,
          ),
          const SizedBox(height: AppSpacing.lg),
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
          const SizedBox(height: AppSpacing.lg),
          const AppTextField(
            label: 'Повторіть пароль',
            icon: Icons.lock_reset_outlined,
            isPassword: true,
          ),
          const SizedBox(height: AppSpacing.xl),
          AppButton(
            label: 'Створити акаунт',
            icon: Icons.check,
            onPressed: () =>
                Navigator.pushReplacementNamed(context, AppRoutes.dashboard),
          ),
          const SizedBox(height: AppSpacing.lg),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Вже є акаунт? Увійти'),
          ),
        ],
      ),
    );
  }
}
