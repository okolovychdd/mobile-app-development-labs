import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iot_home/app/app_routes.dart';
import 'package:iot_home/app/app_theme.dart';
import 'package:iot_home/data/mock_data.dart';
import 'package:iot_home/domain/models/user.dart';
import 'package:iot_home/logic/auth/auth_cubit.dart';
import 'package:iot_home/logic/auth/auth_state.dart';
import 'package:iot_home/widgets/app_button.dart';
import 'package:iot_home/widgets/app_card.dart';
import 'package:iot_home/widgets/info_row.dart';
import 'package:iot_home/widgets/logout_confirm_dialog.dart';
import 'package:iot_home/widgets/profile_summary_card.dart';
import 'package:material_ui/material_ui.dart';

/// Профіль користувача. StatelessWidget: джерело даних — [AuthCubit],
/// тож після редагування імені екран перемальовується реактивно.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _editName(BuildContext context, User user) async {
    final TextEditingController controller = TextEditingController(
      text: user.name,
    );
    final String? name = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Ім’я та прізвище'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Ім’я'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Скасувати'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('Зберегти'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name == null || name.isEmpty || !context.mounted) {
      return;
    }
    await context.read<AuthCubit>().rename(name);
  }

  Future<void> _signOut(BuildContext context) async {
    // Безпечний вихід: без явного підтвердження сесія не завершується.
    final bool confirmed = await showLogoutConfirmDialog(context);
    if (!confirmed || !context.mounted) {
      return;
    }
    await context.read<AuthCubit>().signOut();
    if (!context.mounted) {
      return;
    }
    await Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.login,
      (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Профіль')),
      body: BlocBuilder<AuthCubit, AuthState>(
        builder: (BuildContext context, AuthState state) {
          final User? user = state is AuthSignedIn ? state.user : null;
          if (user == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              ProfileSummaryCard(
                user: user,
                onEdit: () => _editName(context, user),
              ),
              const SizedBox(height: AppSpacing.xl),
              const AppCard(
                padding: EdgeInsets.symmetric(
                  vertical: AppSpacing.xs,
                  horizontal: AppSpacing.lg,
                ),
                child: Column(
                  children: [
                    InfoRow(label: 'Мій дім', value: MockData.homeName),
                    Divider(height: 1, color: AppColors.border),
                    InfoRow(label: 'Сховище', value: 'Локальне (SharedPrefs)'),
                    Divider(height: 1, color: AppColors.border),
                    InfoRow(label: 'Версія', value: '1.0.0'),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              AppButton(
                label: 'Вийти',
                icon: Icons.logout,
                isSecondary: true,
                onPressed: () => _signOut(context),
              ),
            ],
          );
        },
      ),
    );
  }
}
