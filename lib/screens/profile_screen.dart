import 'package:iot_home/app/app_routes.dart';
import 'package:iot_home/app/app_theme.dart';
import 'package:iot_home/app/dependencies.dart';
import 'package:iot_home/data/mock_data.dart';
import 'package:iot_home/domain/models/user.dart';
import 'package:iot_home/widgets/app_button.dart';
import 'package:iot_home/widgets/app_card.dart';
import 'package:iot_home/widgets/info_row.dart';
import 'package:iot_home/widgets/logout_confirm_dialog.dart';
import 'package:iot_home/widgets/profile_summary_card.dart';
import 'package:material_ui/material_ui.dart';

/// Профіль авторизованого користувача + редагування імені + вихід.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({required this.deps, super.key});

  final AppDependencies deps;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  User? _user;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final User? user = await widget.deps.authRepository.currentUser();
    if (!mounted) {
      return;
    }
    setState(() {
      _user = user;
      _loading = false;
    });
  }

  Future<void> _editName() async {
    final User? user = _user;
    if (user == null) {
      return;
    }
    final TextEditingController controller = TextEditingController(
      text: user.name,
    );
    final String? name = await showDialog<String>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Ім’я та прізвище'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Ім’я'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Скасувати'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Зберегти'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name == null || name.isEmpty || !mounted) {
      return;
    }
    final User updated = await widget.deps.authRepository.updateProfile(
      user.copyWith(name: name),
    );
    if (mounted) {
      setState(() => _user = updated);
    }
  }

  Future<void> _signOut() async {
    // Безпечний вихід: без явного підтвердження сесія не завершується.
    final bool confirmed = await showLogoutConfirmDialog(context);
    if (!confirmed || !mounted) {
      return;
    }
    await widget.deps.authRepository.signOut();
    if (mounted) {
      await Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.login,
        (Route<dynamic> route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final User? user = _user;
    return Scaffold(
      appBar: AppBar(title: const Text('Профіль')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                ProfileSummaryCard(user: user, onEdit: _editName),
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
                      InfoRow(
                        label: 'Сховище',
                        value: 'Локальне (SharedPrefs)',
                      ),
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
                  onPressed: _signOut,
                ),
              ],
            ),
    );
  }
}
