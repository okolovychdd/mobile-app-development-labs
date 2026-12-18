## ЛР5 — мережева взаємодія та offline-first кешування

**Джерело даних:** Open-Meteo (`https://api.open-meteo.com/v1/forecast`) — публічне REST API
без ключа, координати дому в Дрогобичі (49.35, 23.5). **HTTP-клієнт:** `http`.

### Що зроблено

| Вимога | Реалізація |
|---|---|
| Мережевий шар за абстракцією | `WeatherRepository` (`lib/domain/repositories/`) → `HttpWeatherRepository` (`lib/data/repositories/`). UI не знає про `http` |
| Парсинг JSON | `WeatherSnapshot.fromJson` (блок `current`), `toJson` для кешу |
| `FutureBuilder` | `WeatherSummary`: `waiting` → індикатор, `hasError` → текст + «Повторити», `hasData` → температура й вологість |
| Offline-first | спочатку мережа → успіх пише кеш у `KeyValueStore`; будь-яка помилка мережі/статус ≠ 2xx/битий JSON → кеш із міткою «з кешу» |
| Обробка виключень | жоден збій не «вбиває» застосунок: `HttpWeatherRepository.load()` ніколи не кидає виняток, поки є кеш; без кешу — `WeatherException` із зрозумілим текстом |
| Ліміт файлів | `http_weather_repository.dart` — 75, `weather_summary.dart` — 116, `weather_snapshot.dart` — 51, `dashboard_screen.dart` — 145 рядків |
| Інверсія залежностей | `AppDependencies.create()` приймає `weatherRepository`; у тестах підставляється `FakeWeatherRepository` |

### Потік даних

```
FutureBuilder → WeatherRepository.load()
   ├─ GET /v1/forecast?...&current=temperature_2m,relative_humidity_2m
   │     ├─ 2xx → WeatherSnapshot.fromJson → store.write('weather:last') → UI
   │     └─ помилка/не-2xx/битий JSON → store.read('weather:last') → UI (isFromCache)
   └─ немає ні мережі, ні кешу → WeatherException → стан Error з кнопкою повтору
```

### Тести (додано 7, разом 38)

- `WeatherSnapshot.fromJson`: блок `current`, відсутність `temperature_2m` → `FormatException`
- успішний запит: дані повернуто, кеш записано
- падіння мережі: другий виклик віддає кеш з `isFromCache == true`
- статус 500: кеш замість винятку
- немає ні мережі, ні кешу: `WeatherException`
- widget-тест `WeatherSummary`: значення з кешу на екрані
- адаптивність: дашборд без overflow на 320 dp і 834 dp

Локально: `flutter analyze --fatal-infos` — 0 issues, `flutter test` — 38/38.
