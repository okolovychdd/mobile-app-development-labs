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

/// Екран авторизації. StatefulWidget тут лише для [TextEditingController];
/// бізнес-логіка й стани входу — в [AuthCubit].
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit(AuthCubit cubit) async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    await cubit.signIn(email: _email.text, password: _password.text);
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
          title: 'Вхід до розумного дому',
          subtitle:
              'Керуйте пристроями, сценами та показниками з одного екрана.',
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
                  onSubmitted: (_) => _submit(context.read<AuthCubit>()),
                ),
                if (error != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  Text(error, style: const TextStyle(color: AppColors.danger)),
                ],
                const SizedBox(height: AppSpacing.xl),
                AppButton(
                  label: busy ? 'Входимо…' : 'Увійти',
                  icon: Icons.arrow_forward,
                  onPressed: busy
                      ? null
                      : () => _submit(context.read<AuthCubit>()),
                ),
                const SizedBox(height: AppSpacing.lg),
                TextButton(
                  onPressed: busy
                      ? null
                      : () => Navigator.pushNamed(context, AppRoutes.register),
                  child: const Text('Немає акаунту? Зареєструватися'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
