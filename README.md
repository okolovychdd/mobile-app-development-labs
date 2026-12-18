# IoT Home — лабораторні з «Розроблення мобільних додатків»

Flutter-застосунок «Розумний дім» (IoT): керування пристроями квартири та показники
середовища. Репозиторій веде роботи з ЛР1 далі; кожна лабораторна — окрема гілка з
Pull Request у `main`.

Виконав: **Околович Михайло-Данило**, група КБ-308.

## Лабораторні

| ЛР | Тема | Гілка | Стан |
|---|---|---|---|
| 1 | Основи розробки інтерактивних застосунків (лічильник з валідацією) | `feature/lab-1-counter` | готово |
| 2 | Кастомні віджети візуальної складової (UI-шар, навігація) | `feature/lab-2-ui` | готово |
| 3 | Бізнес-логіка: локальне сховище, авторизація, CRUD | `feature/lab-3-logic` | готово |
| 4 | Сесія користувача, MQTT-телеметрія, моніторинг мережі | `feature/lab-4-integration` | готово |
| 5 | REST API (Open-Meteo) + offline-кеш | `feature/lab-5-network` | готово |
| 6 | State management (BLoC/Cubit) + DI | `feature/lab-6-state-management` | готово |
| 7 | Нативний плагін ліхтарика (Android/Kotlin) | `feature/lab-7-native` | готово |

Концепція застосунку, на якій будуються всі лаби: [`CONCEPT_IOT.md`](CONCEPT_IOT.md).

## Що вміє зараз (ЛР1–ЛР5)

- **Лічильник (ЛР1):** `StatefulWidget` + `setState`, валідація введення
  (ціле число / `Avada Kedavra` / помилка), `SnackBar` і `errorText` для зворотного зв'язку.
- **UI-шар (ЛР2):** 5 екранів (вхід, реєстрація, головний, пристрій, профіль),
  іменовані маршрути, 9 перевикористовуваних віджетів, mock-дані, адаптивна верстка
  від 320 dp до планшета без overflow.
- **Бізнес-логіка (ЛР3):** `shared_preferences` за абстракцією `KeyValueStore`,
  контракти `AuthRepository`/`DeviceRepository` в `lib/domain`, реалізації в
  `lib/data`; реєстрація й логін із валідацією, CRUD пристроїв через `setState`.
- **Інтеграція (ЛР4):** автологін із локальної сесії (працює офлайн), вихід лише
  через діалог підтвердження, жива температура з MQTT-топіка
  `sensor/temperature` (брокер `broker.hivemq.com`), плашка «немає з'єднання»,
  блокування входу без інтернету, скасування `StreamSubscription` у `dispose`.
- **Мережа (ЛР5):** погода з Open-Meteo через `WeatherRepository` + `http`,
  стани loading/success/error і offline-кеш у `KeyValueStore`.
- **Стан (ЛР6):** усі екрани — `StatelessWidget` + `flutter_bloc` (кубіти
  `AuthCubit`, `DevicesCubit`, `WeatherCubit`, `TelemetryCubit`), залежності
  піднімаються один раз у `IotHomeApp`, прямі виклики репозиторіїв із UI відсутні.
- **Плагін (ЛР7):** власний плагін [`my_flashlight_plugin`](https://github.com/okolovychdd/my_flashlight_plugin)
  (Android/Kotlin, `CameraManager.setTorchMode`, MethodChannel) підключений
  git-залежністю; довге натискання на аватар у дашборді — секретний тригер.
  Без спалаху / на iOS показується діалог, застосунок не падає.

## Запуск

```bash
flutter pub get
flutter run                # пристрій/емулятор
flutter run -d chrome      # швидкий перегляд у браузері
```

Перевірки, які ганяє CI:

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze --fatal-infos
flutter test
```

## Структура

```
lib/
  main.dart                 точка входу (ЛР1)
  lab1_counter.dart         корінь застосунку-лічильника
  app/                      тема, дизайн-токени, маршрути, DI
  logic/                    кубіти BLoC: auth, devices, weather, telemetry
  data/mock_data.dart       статичні дані (пристрої, показники, користувач)
  screens/                  екрани: лічильник, логін, реєстрація, дашборд, пристрій, профіль
  widgets/                  reusable-віджети: кнопка, поле, картка, сітка, плитка показника…
test/                       unit + widget-тести (ЛР1–ЛР7, разом 47)
docs/                       скріншоти, GIF навігації, flutter doctor
```

## Скріншоти

- ЛР1: `docs/screens/lab1_01_start.png` … `lab1_05_reset.png` — стани лічильника.
- ЛР2: `docs/screens/phone_*.png`, `docs/screens/tablet_*.png` — екрани на 375×812
  і 834×1112 dp; демонстрація навігації — `docs/navigation.gif`.

## Ліцензії

Код — MIT, навчальні матеріали — CC BY-SA 4.0 (див. `LICENSE-CODE`, `LICENSE-TEXT`).
Шаблон проєкту й методичні вказівки — з репозиторію курсу
[Berezhnyj/mobile-app-development-labs](https://github.com/Berezhnyj/mobile-app-development-labs).
