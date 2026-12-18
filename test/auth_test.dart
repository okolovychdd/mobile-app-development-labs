import 'package:flutter_test/flutter_test.dart';
import 'package:iot_home/data/repositories/local_auth_repository.dart';
import 'package:iot_home/data/storage/memory_key_value_store.dart';
import 'package:iot_home/domain/repositories/auth_repository.dart';
import 'package:iot_home/domain/validators/auth_validators.dart';

void main() {
  group('валідація', () {
    test('ім’я не повинно містити цифр', () {
      expect(AuthValidators.name('Михайло'), isNull);
      expect(AuthValidators.name('Михайло2'), isNotNull);
      expect(AuthValidators.name(''), isNotNull);
    });

    test('email мусить мати @ і домен', () {
      expect(AuthValidators.email('mk@lpnu.ua'), isNull);
      expect(AuthValidators.email('mk@lpnu'), isNotNull);
      expect(AuthValidators.email('mk.lpnu.ua'), isNotNull);
    });

    test('пароль — мінімум 8 символів', () {
      expect(AuthValidators.password('12345678'), isNull);
      expect(AuthValidators.password('1234567'), isNotNull);
    });

    test('підтвердження має збігатися', () {
      expect(AuthValidators.confirm('secret123', 'secret123'), isNull);
      expect(AuthValidators.confirm('secret', 'secret123'), isNotNull);
    });
  });

  group('LocalAuthRepository', () {
    late LocalAuthRepository repo;

    setUp(() {
      repo = LocalAuthRepository(MemoryKeyValueStore());
    });

    test('реєстрація зберігає користувача і сесію', () async {
      final user = await repo.signUp(
        name: 'Михайло Околович',
        email: 'Mk@LPnu.ua',
        password: 'secret123',
      );
      expect(user.email, 'mk@lpnu.ua');
      expect((await repo.currentUser())?.id, user.id);
    });

    test('повторний email відхиляється', () async {
      await repo.signUp(
        name: 'Михайло',
        email: 'mk@lpnu.ua',
        password: 'secret123',
      );
      expect(
        () => repo.signUp(
          name: 'Інший',
          email: 'mk@lpnu.ua',
          password: 'secret123',
        ),
        throwsA(isA<AuthException>()),
      );
    });

    test('вхід з правильним паролем', () async {
      await repo.signUp(
        name: 'Михайло',
        email: 'mk@lpnu.ua',
        password: 'secret123',
      );
      await repo.signOut();
      expect(await repo.currentUser(), isNull);
      final user = await repo.signIn(
        email: 'mk@lpnu.ua',
        password: 'secret123',
      );
      expect(user.name, 'Михайло');
    });

    test('вхід з неправильним паролем падає', () async {
      await repo.signUp(
        name: 'Михайло',
        email: 'mk@lpnu.ua',
        password: 'secret123',
      );
      expect(
        () => repo.signIn(email: 'mk@lpnu.ua', password: 'wrong-pass'),
        throwsA(isA<AuthException>()),
      );
    });

    test('невідомий email падає', () async {
      expect(
        () => repo.signIn(email: 'no@lpnu.ua', password: 'secret123'),
        throwsA(isA<AuthException>()),
      );
    });

    test('оновлення профілю не втрачає пароль', () async {
      final user = await repo.signUp(
        name: 'Михайло',
        email: 'mk@lpnu.ua',
        password: 'secret123',
      );
      await repo.updateProfile(user.copyWith(name: 'Михайло-Данило'));
      expect((await repo.currentUser())?.name, 'Михайло-Данило');
      await repo.signOut();
      final again = await repo.signIn(
        email: 'mk@lpnu.ua',
        password: 'secret123',
      );
      expect(again.name, 'Михайло-Данило');
    });
  });
}
