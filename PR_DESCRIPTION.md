# ЛР2 — UI-шар застосунку «Розумний дім» (Flutter)

## Що зроблено

Реалізовано візуальну складову IoT-застосунку без бізнес-логіки: 5 незалежних екранів,
іменовані маршрути, адаптивна верстка (телефон 375dp → планшет), повна декомпозиція на
перевикористовувані віджети.

### Екрани (`lib/screens/`)

| Екран | Файл | Що показує |
|---|---|---|
| `LoginScreen` | `login_screen.dart` | вхід: email, пароль, кнопка «Увійти», перехід на реєстрацію |
| `RegistrationScreen` | `registration_screen.dart` | реєстрація: ім'я, email, пароль, підтвердження |
| `DashboardScreen` | `dashboard_screen.dart` | головний екран: вітання, 3 показники, сітка пристроїв |
| `UserProfileScreen` | `profile_screen.dart` | профіль: аватар, ПІБ, email, налаштування, вихід |
| `DeviceDetailsScreen` | `device_details_screen.dart` | картка пристрою: стан, кімната, тип, зв'язок, протокол |

### Кастомні віджети (`lib/widgets/`)

| Віджет | Призначення | Параметри конструктора |
|---|---|---|
| `AppButton` | єдина кнопка (filled/outlined, з іконкою) | `label`, `onPressed`, `icon`, `isSecondary` |
| `AppTextField` | текстове поле з підписом | `label`, `hint`, `icon`, `isPassword`, `keyboardType` |
| `AppCard` | базова поверхня з рамкою і відступами | `child`, `padding` |
| `AuthScaffold` | спільний каркас авторизації | `title`, `subtitle`, `child` |
| `DeviceCard` | картка пристрою | `device`, `onTap` |
| `DeviceGrid` | адаптивна сітка 1–3 колонки | `devices`, `onSelect` |
| `StatTile` | плитка показника | `metric` |
| `SectionHeader` | заголовок секції з дією | `title`, `actionLabel`, `onAction` |
| `InfoRow` | рядок «підпис — значення» (профіль, характеристики) | `label`, `value`, `icon` |

### Навігація

Іменовані маршрути в `lib/app/app_routes.dart`, таблиця маршрутів — `main.dart`:
`/` → `/register` → `/dashboard` → `/profile` → `/device` (з передачею об'єкта `Device`
через `arguments`). Використано `Navigator.pushNamed`, `pushReplacementNamed`,
`pushNamedAndRemoveUntil`, `pop`.

### Адаптивність

- `AuthScaffold` — `LayoutBuilder`: від 600dp форма центрується в `maxWidth: 520`;
- `DeviceGrid` — `crossAxisCount` від ширини (1 колонка < 360dp, 2 — телефон/планшет, 3 — широкий екран);
- `DashboardScreen` — показники: ряд `Expanded` на планшеті, горизонтальний скрол на телефоні;
- перевірено на 375×812 і 834×1112 — overflow відсутній.

### Якість коду

- `flutter analyze` — **No issues found** (лінтер з ЛР1: `lines_longer_than_80_chars`,
  `prefer_single_quotes`, `require_trailing_commas`, `prefer_const_constructors`,
  `always_use_package_imports`, `dead_code: error`);
- 4 widget-тести (`flutter test` — All tests passed), з них два перевіряють відсутність
  overflow на 320dp і 834dp через `tester.view.physicalSize`;
- найбільший файл — 119 рядків (`mock_data.dart`), решта < 100 (ліміт 160, ціль 120).

## Медіа-докази

- `docs/screens/` — скріншоти всіх екранів на телефоні та планшеті;
- `docs/navigation.gif` — демонстрація навігації.

## Виконав

Околович Михайло-Данило, група КБ-308, варіант 12.
