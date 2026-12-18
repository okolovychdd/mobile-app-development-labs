import 'package:iot_home/app/app_routes.dart';
import 'package:iot_home/app/app_theme.dart';
import 'package:iot_home/app/dependencies.dart';
import 'package:iot_home/domain/repositories/auth_repository.dart';
import 'package:iot_home/domain/validators/auth_validators.dart';
import 'package:iot_home/widgets/app_button.dart';
import 'package:iot_home/widgets/app_text_field.dart';
import 'package:iot_home/widgets/auth_scaffold.dart';
import 'package:material_ui/material_ui.dart';

/// Екран авторизації: валідація полів + перевірка даних у сховищі.
class LoginScreen extends StatefulWidget {
  const LoginScreen({required this.deps, super.key});

  final AppDependencies deps;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    // Вхід — мережева операція: без інтернету запит не виконуємо взагалі.
    final bool online = await widget.deps.connectivityMonitor.checkOnline();
    if (!mounted) {
      return;
    }
    if (!online) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Немає з’єднання з інтернетом — вхід заблоковано.'),
        ),
      );
      return;
    }
    try {
      await widget.deps.authRepository.signIn(
        email: _email.text,
        password: _password.text,
      );
      if (!mounted) {
        return;
      }
      await Navigator.pushReplacementNamed(context, AppRoutes.dashboard);
    } on AuthException catch (error) {
      if (mounted) {
        setState(() => _error = error.message);
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Вхід до розумного дому',
      subtitle: 'Керуйте пристроями, сценами та показниками з одного екрана.',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              label: 'Email',
              hint: 'you@lpnu.ua',
              icon: Icons.mail_outline,
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              validator: AuthValidators.email,
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              label: 'Пароль',
              icon: Icons.lock_outline,
              controller: _password,
              isPassword: true,
              validator: AuthValidators.password,
              onSubmitted: (_) => _submit(),
            ),
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.md),
              Text(_error!, style: const TextStyle(color: AppColors.danger)),
            ],
            const SizedBox(height: AppSpacing.xl),
            AppButton(
              label: _loading ? 'Входимо…' : 'Увійти',
              icon: Icons.arrow_forward,
              onPressed: _loading ? null : _submit,
            ),
            const SizedBox(height: AppSpacing.lg),
            TextButton(
              onPressed: _loading
                  ? null
                  : () => Navigator.pushNamed(context, AppRoutes.register),
              child: const Text('Немає акаунту? Зареєструватися'),
            ),
          ],
        ),
      ),
    );
  }
}
