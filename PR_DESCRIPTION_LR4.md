## ЛР4 — сесія користувача, MQTT та моніторинг мережі

**Брокер:** `broker.hivemq.com:1883` (публічний HiveMQ), **топік:**
`sensor/temperature`, QoS 0. Симуляція даних — будь-який MQTT-клієнт
(HiveMQ Web Client, MQTT Explorer) або скрипт:

```bash
mosquitto_pub -h broker.hivemq.com -t sensor/temperature -m '{"value": 23.5}'
```

### Що зроблено

| Вимога | Реалізація |
|---|---|
| Автологін | `main()` читає сесію з локального сховища й обирає стартовий маршрут: є сесія → `Dashboard`, немає → `Login`. Мережа не потрібна, тому працює й офлайн |
| Вихід із підтвердженням | `showLogoutConfirmDialog` (`lib/widgets/logout_confirm_dialog.dart`) — `true` лише після явного «Вийти» |
| MQTT | `MqttTelemetrySource` (`lib/data/services/`) за контрактом `TelemetrySource` (`lib/domain/services/`) |
| Мережа | `ConnectivityPlusMonitor` за контрактом `ConnectivityMonitor` |
| Блокування входу без інтернету | `LoginScreen._submit` перевіряє `checkOnline()` до виклику репозиторію → `SnackBar`, перехід не відбувається |
| Плашка в реальному часі | `OfflineBanner` + підписка на `onStatusChanged` у `TelemetryPanel` |
| Відсутність витоків | `StreamSubscription? _networkSub/_telemetrySub` скасовуються в `dispose()`, там же `telemetrySource.dispose()` |

### Потік даних

```
MQTT payload → MqttTelemetrySource (parse через Telemetry.tryParse)
            → Stream<double> → TelemetryPanel (setState)
            → TemperatureCard (значення + стан каналу)
```

Стан каналу виводиться чотирма станами: `connecting` (жовтий), `live` (зелений),
`waiting` (сірий), `offline` (червоний). Некоректний payload (`гаряче`, `{}`,
порожній рядок) не кидає виняток — `Telemetry.tryParse` повертає `null`, потік живий.

### Архітектура

- `lib/domain/services/connectivity_monitor.dart` — `ConnectivityMonitor`
- `lib/domain/services/telemetry_source.dart` — `TelemetrySource`
- `lib/domain/models/telemetry.dart` — незмінна модель + парсер payload
- `lib/data/services/connectivity_plus_monitor.dart`, `mqtt_telemetry_source.dart` — імплементації
- `AppDependencies.create()` приймає обидва сервіси як опційні параметри, тому в тестах підставляються фейки (нативні плагіни в unit-тестах не запускаються).

### Тести (додано 8, разом 31)

- `Telemetry.tryParse`: число, кома як розділювач, JSON, сміття → `null`
- офлайн-дашборд: плашка є, кешовані пристрої на місці, `connect()` не викликається
- онлайн: `connectCalls == 1`, значення `21.5 °C` доходить до картки, статус `live`
- втрата мережі після входу: плашка + статус `offline`
- логін без інтернету: `SnackBar`, користувач лишається на екрані входу

Локально: `flutter analyze` — 0 issues, `flutter test` — 31/31.
