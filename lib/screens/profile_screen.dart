import 'package:iot_home/app/app_routes.dart';
import 'package:iot_home/app/app_theme.dart';
import 'package:iot_home/data/mock_data.dart';
import 'package:iot_home/widgets/app_button.dart';
import 'package:iot_home/widgets/app_card.dart';
import 'package:iot_home/widgets/info_row.dart';
import 'package:material_ui/material_ui.dart';

/// Профіль користувача (mock-дані, без бізнес-логіки).
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Профіль')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          AppCard(
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 28,
                  child: Text('МО', style: TextStyle(fontSize: 16)),
                ),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        MockData.userName,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        MockData.userEmail,
                        style: theme.textTheme.bodySmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          const AppCard(
            padding: EdgeInsets.symmetric(
              vertical: AppSpacing.xs,
              horizontal: AppSpacing.lg,
            ),
            child: Column(
              children: [
                InfoRow(
                  icon: Icons.hub_outlined,
                  label: 'Мій дім',
                  value: MockData.homeName,
                ),
                Divider(height: 1, color: AppColors.border),
                InfoRow(
                  icon: Icons.notifications_none,
                  label: 'Сповіщення',
                  value: 'Увімкнено',
                ),
                Divider(height: 1, color: AppColors.border),
                InfoRow(
                  icon: Icons.devices_other,
                  label: 'Пристроїв',
                  value: '6',
                ),
                Divider(height: 1, color: AppColors.border),
                InfoRow(
                  icon: Icons.info_outline,
                  label: 'Версія',
                  value: '1.0.0',
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          AppButton(
            label: 'Вийти',
            icon: Icons.logout,
            isSecondary: true,
            onPressed: () => Navigator.pushNamedAndRemoveUntil(
              context,
              AppRoutes.login,
              (route) => false,
            ),
          ),
        ],
      ),
    );
  }
}
