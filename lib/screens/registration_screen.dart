import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iot_home/app/app_routes.dart';
import 'package:iot_home/app/app_theme.dart';
import 'package:iot_home/domain/validators/auth_validators.dart';
import 'package:iot_home/logic/auth/auth_cubit.dart';
import 'package:iot_home/logic/auth/auth_state.dart';
import 'package:iot_home/widgets/app_button.dart';
import 'package:iot_home/widgets/app_text_field.dart';
import 'package:iot_home/widgets/auth_scaffold.dart';
import 'package:material_ui/material_ui.dart';

/// Екран реєстрації: валідація полів, запис користувача — через [AuthCubit].
class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit(AuthCubit cubit) async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    await cubit.signUp(
      name: _name.text,
      email: _email.text,
      password: _password.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listenWhen: (AuthState prev, AuthState next) =>
          next is AuthFailure || next is AuthSignedIn,
      listener: (BuildContext context, AuthState state) {
        if (state is AuthSignedIn) {
          Navigator.pushReplacementNamed(context, AppRoutes.dashboard);
        } else if (state is AuthFailure) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      builder: (BuildContext context, AuthState state) {
        final bool busy = state is AuthLoading;
        final String? error = state is AuthFailure ? state.message : null;
        return AuthScaffold(
          title: 'Створення акаунту',
          subtitle: 'Підключіть свій дім і додайте перші пристрої.',
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  label: 'Ім’я та прізвище',
                  hint: 'Михайло Околович',
                  icon: Icons.person_outline,
                  controller: _name,
                  validator: AuthValidators.name,
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: 'Email',
                  hint: 'you@lpnu.ua',
                  icon: Icons.mail_outline,
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  validator: AuthValidators.email,
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: 'Пароль',
                  hint: 'Мінімум 8 символів',
                  icon: Icons.lock_outline,
                  controller: _password,
                  isPassword: true,
                  validator: AuthValidators.password,
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: 'Повторіть пароль',
                  icon: Icons.lock_reset_outlined,
                  controller: _confirm,
                  isPassword: true,
                  validator: (String? value) =>
                      AuthValidators.confirm(value, _password.text),
                ),
                if (error != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  Text(error, style: const TextStyle(color: AppColors.danger)),
                ],
                const SizedBox(height: AppSpacing.xl),
                AppButton(
                  label: busy ? 'Створюємо…' : 'Створити акаунт',
                  icon: Icons.check,
                  onPressed: busy
                      ? null
                      : () => _submit(context.read<AuthCubit>()),
                ),
                const SizedBox(height: AppSpacing.lg),
                TextButton(
                  onPressed: busy ? null : () => Navigator.pop(context),
                  child: const Text('Вже є акаунт? Увійти'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
