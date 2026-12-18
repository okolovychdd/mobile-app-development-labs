import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iot_home/domain/models/user.dart';
import 'package:iot_home/domain/repositories/auth_repository.dart';
import 'package:iot_home/domain/services/connectivity_monitor.dart';
import 'package:iot_home/logic/auth/auth_state.dart';

/// Бізнес-логіка авторизації: єдине місце, де UI-шар звертається до
/// [AuthRepository]. Віджети лише надсилають виклики та реагують на стани.
class AuthCubit extends Cubit<AuthState> {
  AuthCubit({required this.repository, required this.connectivity})
    : super(const AuthIdle());

  final AuthRepository repository;
  final ConnectivityMonitor connectivity;

  /// Відновлює сесію з локального сховища (викликається на старті).
  Future<void> restore() async {
    final User? user = await repository.currentUser();
    emit(user == null ? const AuthIdle() : AuthSignedIn(user));
  }

  Future<bool> signIn({required String email, required String password}) async {
    if (!await connectivity.checkOnline()) {
      emit(
        const AuthFailure('Немає з’єднання з інтернетом — вхід заблоковано.'),
      );
      return false;
    }
    emit(const AuthLoading());
    try {
      final User user = await repository.signIn(
        email: email,
        password: password,
      );
      emit(AuthSignedIn(user));
      return true;
    } on AuthException catch (error) {
      emit(AuthFailure(error.message));
      return false;
    }
  }

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    emit(const AuthLoading());
    try {
      emit(
        AuthSignedIn(
          await repository.signUp(name: name, email: email, password: password),
        ),
      );
      return true;
    } on AuthException catch (error) {
      emit(AuthFailure(error.message));
      return false;
    }
  }

  Future<void> rename(String name) async {
    final AuthState current = state;
    if (current is! AuthSignedIn || name.trim().isEmpty) {
      return;
    }
    final User updated = await repository.updateProfile(
      current.user.copyWith(name: name.trim()),
    );
    emit(AuthSignedIn(updated));
  }

  Future<void> signOut() async {
    await repository.signOut();
    emit(const AuthIdle());
  }
}
