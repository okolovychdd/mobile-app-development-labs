import 'package:iot_home/app/app_theme.dart';
import 'package:iot_home/domain/models/user.dart';
import 'package:iot_home/widgets/app_card.dart';
import 'package:material_ui/material_ui.dart';

/// Картка авторизованого користувача з кнопкою редагування імені.
class ProfileSummaryCard extends StatelessWidget {
  const ProfileSummaryCard({
    required this.user,
    required this.onEdit,
    super.key,
  });

  final User? user;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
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
                Text(user?.name ?? 'Гість', style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  user?.email ?? '—',
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Редагувати ім’я',
            onPressed: user == null ? null : onEdit,
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
    );
  }
}
