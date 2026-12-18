import 'package:iot_home/app/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Діалог підтвердження виходу із сесії.
///
/// Повертає `true`, лише якщо користувач явно підтвердив вихід:
/// випадкове натискання або закриття діалогу не розлогінює застосунок.
Future<bool> showLogoutConfirmDialog(BuildContext context) async {
  final bool? confirmed = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) => AlertDialog(
      title: const Text('Завершити сесію?'),
      content: const Text(
        'Профіль і збережені дані залишаться на пристрої, '
        'але для продовження роботи потрібно буде увійти знову.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Скасувати'),
        ),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: AppColors.danger),
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text('Вийти'),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
