import 'package:iot_home/domain/models/user.dart';

/// Помилка бізнес-логіки авторизації (текст показується на UI).
class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Контракт авторизації. UI залежить тільки від цієї абстракції,
/// тому локальне сховище можна замінити на REST API без змін в екранах.
abstract interface class AuthRepository {
  Future<User?> currentUser();

  Future<User> signUp({
    required String name,
    required String email,
    required String password,
  });

  Future<User> signIn({required String email, required String password});

  Future<void> signOut();

  Future<User> updateProfile(User user);
}
