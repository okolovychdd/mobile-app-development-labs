import 'dart:convert';

import 'package:crypto/crypto.dart';

import 'package:iot_home/data/storage/key_value_store.dart';
import 'package:iot_home/domain/models/user.dart';
import 'package:iot_home/domain/repositories/auth_repository.dart';

/// Один запис користувача у сховищі (пароль зберігається як sha256+сіль).
class _UserRecord {
  const _UserRecord({
    required this.user,
    required this.salt,
    required this.passwordHash,
  });

  factory _UserRecord.fromJson(Map<String, Object?> json) {
    return _UserRecord(
      user: User.fromJson((json['user']! as Map<Object?, Object?>).cast()),
      salt: json['salt']! as String,
      passwordHash: json['hash']! as String,
    );
  }

  final User user;
  final String salt;
  final String passwordHash;

  Map<String, Object?> toJson() => <String, Object?>{
    'user': user.toJson(),
    'salt': salt,
    'hash': passwordHash,
  };
}

/// Локальна авторизація поверх [KeyValueStore].
/// UI не знає нічого про SharedPreferences — тільки про контракт.
class LocalAuthRepository implements AuthRepository {
  LocalAuthRepository(this._store);

  static const String _usersKey = 'auth_users';
  static const String _sessionKey = 'auth_session_user_id';

  final KeyValueStore _store;

  @override
  Future<User?> currentUser() async {
    final String? id = await _store.read(_sessionKey);
    if (id == null) {
      return null;
    }
    for (final _UserRecord record in await _readUsers()) {
      if (record.user.id == id) {
        return record.user;
      }
    }
    return null;
  }

  @override
  Future<User> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final List<_UserRecord> records = await _readUsers();
    final String normalized = email.trim().toLowerCase();
    for (final _UserRecord record in records) {
      if (record.user.email == normalized) {
        throw const AuthException('Користувач з таким email вже існує');
      }
    }
    final String salt = _saltFor(normalized);
    final User user = User(
      id: 'u${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      email: normalized,
    );
    records.add(
      _UserRecord(user: user, salt: salt, passwordHash: _hash(password, salt)),
    );
    await _writeUsers(records);
    await _store.write(_sessionKey, user.id);
    return user;
  }

  @override
  Future<User> signIn({required String email, required String password}) async {
    final String normalized = email.trim().toLowerCase();
    for (final _UserRecord record in await _readUsers()) {
      if (record.user.email != normalized) {
        continue;
      }
      if (record.passwordHash != _hash(password, record.salt)) {
        throw const AuthException('Невірний пароль');
      }
      await _store.write(_sessionKey, record.user.id);
      return record.user;
    }
    throw const AuthException('Користувача з таким email не знайдено');
  }

  @override
  Future<void> signOut() => _store.delete(_sessionKey);

  @override
  Future<User> updateProfile(User user) async {
    final List<_UserRecord> records = await _readUsers();
    for (int i = 0; i < records.length; i++) {
      if (records[i].user.id == user.id) {
        records[i] = _UserRecord(
          user: user,
          salt: records[i].salt,
          passwordHash: records[i].passwordHash,
        );
        await _writeUsers(records);
        return user;
      }
    }
    throw const AuthException('Користувача не знайдено');
  }

  Future<List<_UserRecord>> _readUsers() async {
    final String? raw = await _store.read(_usersKey);
    if (raw == null || raw.isEmpty) {
      return <_UserRecord>[];
    }
    final List<Object?> list = jsonDecode(raw) as List<Object?>;
    return list
        .map(
          (Object? e) =>
              _UserRecord.fromJson((e! as Map<Object?, Object?>).cast()),
        )
        .toList();
  }

  Future<void> _writeUsers(List<_UserRecord> records) {
    final String raw = jsonEncode(
      records.map((_UserRecord r) => r.toJson()).toList(),
    );
    return _store.write(_usersKey, raw);
  }

  static String _saltFor(String email) => 'mochi:$email';

  static String _hash(String password, String salt) {
    return sha256.convert(utf8.encode('$salt|$password')).toString();
  }
}
