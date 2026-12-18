import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:iot_home/app/dependencies.dart';
import 'package:iot_home/data/repositories/http_weather_repository.dart';
import 'package:iot_home/data/storage/memory_key_value_store.dart';
import 'package:iot_home/domain/models/weather_snapshot.dart';
import 'package:iot_home/domain/repositories/weather_repository.dart';
import 'package:iot_home/widgets/weather_summary.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fakes.dart';
import 'support/harness.dart';

const String _okBody =
    '{"current":{"time":"2026-12-18T14:00","temperature_2m":-2.4,'
    '"relative_humidity_2m":81}}';

void main() {
  group('WeatherSnapshot.fromJson', () {
    test('читає блок current', () {
      final WeatherSnapshot snap = WeatherSnapshot.fromJson(
        jsonDecode(_okBody) as Map<String, dynamic>,
      );

      expect(snap.temperature, -2.4);
      expect(snap.humidity, 81);
      expect(snap.temperatureLabel, '-2.4 °C');
      expect(snap.observedAt.hour, 14);
    });

    test('без temperature_2m кидає FormatException', () {
      expect(
        () => WeatherSnapshot.fromJson(<String, dynamic>{
          'current': <String, dynamic>{},
        }),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('HttpWeatherRepository (offline-first)', () {
    test('успішний запит повертає дані й пише кеш', () async {
      final MemoryKeyValueStore store = MemoryKeyValueStore();
      final HttpWeatherRepository repo = HttpWeatherRepository(
        store: store,
        client: MockClient((http.Request request) async {
          expect(
            request.url.queryParameters['current'],
            contains('temperature'),
          );
          return http.Response(_okBody, 200);
        }),
      );

      final WeatherSnapshot snap = await repo.load();

      expect(snap.temperature, -2.4);
      expect(snap.isFromCache, isFalse);
      expect(await store.read(HttpWeatherRepository.cacheKey), isNotNull);
    });

    test('мережа впала → віддає кеш із міткою', () async {
      final MemoryKeyValueStore store = MemoryKeyValueStore();
      int calls = 0;
      final HttpWeatherRepository repo = HttpWeatherRepository(
        store: store,
        client: MockClient((http.Request request) async {
          calls++;
          if (calls > 1) {
            throw http.ClientException('немає мережі');
          }
          return http.Response(_okBody, 200);
        }),
      );

      await repo.load();
      final WeatherSnapshot cached = await repo.load();

      expect(cached.isFromCache, isTrue);
      expect(cached.temperature, -2.4);
    });

    test('статус 500 → кеш, а не виняток', () async {
      final MemoryKeyValueStore store = MemoryKeyValueStore();
      int calls = 0;
      final HttpWeatherRepository repo = HttpWeatherRepository(
        store: store,
        client: MockClient((http.Request request) async {
          calls++;
          return http.Response(
            calls > 1 ? 'oops' : _okBody,
            calls > 1 ? 500 : 200,
          );
        }),
      );

      await repo.load();
      final WeatherSnapshot cached = await repo.load();

      expect(cached.isFromCache, isTrue);
    });

    test('немає ні мережі, ні кешу → WeatherException', () async {
      final HttpWeatherRepository repo = HttpWeatherRepository(
        store: MemoryKeyValueStore(),
        client: MockClient((http.Request request) async {
          throw http.ClientException('offline');
        }),
      );

      expect(repo.load(), throwsA(isA<WeatherException>()));
    });
  });

  testWidgets('WeatherSummary показує кеш із попередженням', (tester) async {
    final AppDependencies deps = AppDependencies.withStore(
      MemoryKeyValueStore(),
      connectivityMonitor: FakeConnectivityMonitor(),
      telemetrySource: FakeTelemetrySource(),
      weatherRepository: FakeWeatherRepository(
        snapshot: WeatherSnapshot(
          temperature: -2.4,
          humidity: 81,
          observedAt: DateTime(2026, 12, 18, 14),
          isFromCache: true,
        ),
      ),
    );

    await tester.pumpWidget(
      wrapScreens(deps, const Scaffold(body: WeatherSummary())),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('-2.4 °C'), findsOneWidget);
    expect(find.text('Погода на вулиці'), findsOneWidget);
  });
}
