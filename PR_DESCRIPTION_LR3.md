# ЛР3 — бізнес-логіка: локальне сховище, авторизація, CRUD

## Стек зберігання

**`shared_preferences`** — локальне key-value сховище на пристрої, обгорнуте у власну
абстракцію `KeyValueStore`. Паролі не зберігаються відкритим текстом: зберігається
`sha256(salt | password)` з сіллю, прив'язаною до email.

## Шари (Separation of Concerns)

```
lib/domain/                     domain — правила, без жодного import з UI/сховища
  models/user.dart              незмінна модель (final поля, copyWith, toJson)
  models/device.dart            Device / DeviceKind / Metric
  validators/auth_validators.dart   правила валідації (ім'я, email, пароль, підтвердження)
  repositories/auth_repository.dart    abstract interface AuthRepository + AuthException
  repositories/device_repository.dart  abstract interface DeviceRepository
lib/data/                       data — реалізації сховища
  storage/key_value_store.dart        абстракція сховища
  storage/prefs_key_value_store.dart  SharedPreferences
  storage/memory_key_value_store.dart пам'ять (тести)
  repositories/local_auth_repository.dart    AuthRepository → KeyValueStore
  repositories/local_device_repository.dart  DeviceRepository → KeyValueStore
lib/app/dependencies.dart       збирання залежностей (UI отримує абстракції)
lib/screens/, lib/widgets/      UI — залежить тільки від інтерфейсів
```

**Інверсія залежностей:** екрани приймають `AppDependencies` (у якому поля типів
`AuthRepository` / `DeviceRepository` — інтерфейси), тож заміна локального сховища на
REST API у ЛР5 не потребує змін в UI: достатньо нової реалізації контракту.

## Що працює

- **Реєстрація** з валідацією: ім'я без цифр, email з `@` і доменом, пароль ≥ 8 символів,
  підтвердження; помилки показуються під полем, операція блокується.
- **Вхід**: звірка email + хешу пароля; `success` → дашборд, `fail` → повідомлення
  («Невірний пароль» / «Користувача не знайдено»), перехід блокується.
- **CRUD пристроїв** на головному екрані: створення (FAB → діалог), редагування,
  видалення (з підтвердженням), список читається зі сховища, `CircularProgressIndicator`
  під час асинхронних операцій, `RefreshIndicator` для перечитування.
- **Профіль**: ПІБ і email авторизованого користувача, редагування імені через
  `updateProfile`, вихід (`signOut` → екран входу).
- **Персистентність**: дані лежать у сховищі, тому переживають перезапуск застосунку
  (перевірено тестом «дані зберігаються між запусками»).

## Перевірки

```
flutter analyze → No issues found      (лінтер курсу: 80 символів, single quotes, const)
flutter test    → 24/24 passed
dart format     → без змін
найбільший файл → 146 рядків (device_details_screen.dart)
```

Тести: 4 групи валідації, 6 сценаріїв `LocalAuthRepository` (реєстрація, дубль email,
вхід, невірний пароль, невідомий email, оновлення профілю без втрати пароля),
3 сценарії `LocalDeviceRepository` (сідинг, CRUD, персистентність), 6 widget-тестів
(валідація на екрані входу, дашборд зі сховища, overflow на 320/834 dp).

## Медіа-докази

`docs/screens/lab3_01_login_validation.png`, `lab3_02_register_validation.png` —
реакція форм на невалідні дані. Відеодемонстрацію повного флоу (реєстрація → логін →
CRUD → перезапуск) додаю окремим посиланням у коментарі до PR.

## Виконав

Околович Михайло-Данило, група КБ-308.
