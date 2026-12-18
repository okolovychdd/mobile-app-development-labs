import 'package:iot_home/domain/models/user.dart';

/// Стани підсистеми авторизації. Усі — незмінні (immutable).
sealed class AuthState {
  const AuthState();
}

/// Немає активної сесії (стартовий стан або після виходу).
class AuthIdle extends AuthState {
  const AuthIdle();
}

/// Виконується мережева операція входу/реєстрації.
class AuthLoading extends AuthState {
  const AuthLoading();
}

/// Операція відхилена; [message] показується користувачу.
class AuthFailure extends AuthState {
  const AuthFailure(this.message);

  final String message;
}

/// Користувач авторизований.
class AuthSignedIn extends AuthState {
  const AuthSignedIn(this.user);

  final User user;
}
