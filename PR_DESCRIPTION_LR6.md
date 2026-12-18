## ЛР6 — рефакторинг на State Management (BLoC/Cubit) + Dependency Injection

### Обраний стек

`flutter_bloc` (Cubit). Кубіти — це чисті Dart-класи без залежності від `flutter`,
стан — імутабельні `sealed`-ієрархії (`AuthState`, `DevicesState`, `WeatherState`,
`TelemetryState`).

| Кубіт | Відповідальність |
|---|---|
| `AuthCubit` | вхід/реєстрація/вихід, зміна імені, перевірка мережі перед логіном |
| `DevicesCubit` | CRUD пристроїв (load/add/update/remove) |
| `WeatherCubit` | завантаження погоди з Open-Meteo (мережа → кеш) |
| `TelemetryCubit` | підписки MQTT + connectivity, скасування підписок у `close()` |

### Dependency Injection

- `RepositoryProvider<AppDependencies>` у корені — єдиний контейнер залежностей.
- Кубіти створюються у `BlocProvider` **один раз на життєвий цикл застосунку**
  (singleton), закриваються автоматично разом із провайдером.
- У жодному віджеті немає виклику конструктора репозиторію чи сервісу —
  перевірено `grep` по `lib/screens` і `lib/widgets`: згадок `Repository` немає.

### Викорінення StatefulWidget

| Показник | Значення |
|---|---|
| `StatelessWidget`-файлів | 21 (23 класи) |
| `StatefulWidget`-файлів | 4 |
| Із них дозволені винятки | `login_screen`, `registration_screen` (тільки `TextEditingController`), `device_form_dialog` (контролери полів), `counter_screen` (окремий застосунок ЛР1) |

`setState` не використовується для бізнес-даних: він лишився тільки в
`counter_screen` (ЛР1, демонстрація `setState`) і в діалозі форми пристрою —
для локального стану полів.

### Приклад потоку даних (кнопка → екран)

```
натиск «Пристрій» у DashboardScreen (StatelessWidget)
  → showDeviceFormDialog → Device
  → context.read<DevicesCubit>().add(device)
  → DevicesCubit → DeviceRepository.add → emit(DevicesLoaded(newList))
  → BlocBuilder<DevicesCubit, DevicesState> перемальовує DeviceGrid
```

### Ліміт файлів (< 150 LOC)

Найбільші файли: `device_details_screen.dart` — 114, `dashboard_screen.dart` — 122,
`login_screen.dart` — 126, `registration_screen.dart` — 129,
`local_auth_repository.dart` — 149. Для дотримання ліміту екран пристрою
декомпозовано: візуальна частина винесена в `widgets/device_overview.dart`.

### Тести (додано 7, разом 45)

- `AuthCubit`: офлайн-логін → `AuthFailure` і сесія не створюється; реєстрація → `AuthSignedIn`; вихід → `AuthIdle`
- `DevicesCubit`: `load` → 6 пристроїв, `add` → 7; збій сховища → `DevicesError` без винятку
- `WeatherCubit`: успіх → `WeatherLoaded`, помилка → `WeatherError`
- `TelemetryCubit`: значення MQTT і стан мережі потрапляють у стан; `close()` викликає `dispose()` джерела (перевірка на витоки)
- widget-тести екранів переписані на провайдери (`test/support/harness.dart`), 320 dp і 834 dp без overflow

Локально: `flutter analyze --fatal-infos` — 0 issues, `flutter test` — 45/45.
