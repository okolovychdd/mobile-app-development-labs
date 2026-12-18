import 'package:flutter_test/flutter_test.dart';
import 'package:iot_home/app/app_theme.dart';
import 'package:iot_home/app/dependencies.dart';
import 'package:iot_home/data/storage/memory_key_value_store.dart';
import 'package:iot_home/domain/models/telemetry.dart';
import 'package:iot_home/screens/dashboard_screen.dart';
import 'package:iot_home/screens/login_screen.dart';
import 'package:iot_home/widgets/offline_banner.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fakes.dart';

AppDependencies depsWith({
  required FakeConnectivityMonitor network,
  required FakeTelemetrySource telemetry,
}) {
  return AppDependencies.withStore(
    MemoryKeyValueStore(),
    connectivityMonitor: network,
    telemetrySource: telemetry,
    weatherRepository: FakeWeatherRepository(),
  );
}

Widget wrap(Widget child) => MaterialApp(theme: AppTheme.light, home: child);

void main() {
  group('Telemetry.tryParse', () {
    test('приймає число та кому як розділювач', () {
      final Telemetry? plain = Telemetry.tryParse('23.5', topic: 't');
      final Telemetry? comma = Telemetry.tryParse('23,5', topic: 't');

      expect(plain?.value, 23.5);
      expect(comma?.value, 23.5);
      expect(plain?.formatted, '23.5 °C');
    });

    test('приймає JSON-payload', () {
      final Telemetry? parsed = Telemetry.tryParse(
        '{"value": -4.25, "unit": "C"}',
        topic: 'sensor/temperature',
      );

      expect(parsed?.value, -4.25);
      expect(parsed?.topic, 'sensor/temperature');
    });

    test('повертає null на смітті замість винятку', () {
      expect(Telemetry.tryParse('', topic: 't'), isNull);
      expect(Telemetry.tryParse('   ', topic: 't'), isNull);
      expect(Telemetry.tryParse('гаряче', topic: 't'), isNull);
      expect(Telemetry.tryParse('{}', topic: 't'), isNull);
    });
  });

  testWidgets('офлайн: плашка попереджає, кешовані дані лишаються', (
    tester,
  ) async {
    final FakeConnectivityMonitor network = FakeConnectivityMonitor(
      online: false,
    );
    final FakeTelemetrySource telemetry = FakeTelemetrySource();

    await tester.pumpWidget(
      wrap(
        DashboardScreen(
          deps: depsWith(network: network, telemetry: telemetry),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(OfflineBanner), findsOneWidget);
    expect(find.textContaining('Немає з’єднання'), findsOneWidget);
    expect(find.text('Пристрої (6)'), findsOneWidget);
    expect(telemetry.connectCalls, 0);
  });

  testWidgets('онлайн: значення з MQTT доходить до картки', (tester) async {
    final FakeConnectivityMonitor network = FakeConnectivityMonitor();
    final FakeTelemetrySource telemetry = FakeTelemetrySource();

    await tester.pumpWidget(
      wrap(
        DashboardScreen(
          deps: depsWith(network: network, telemetry: telemetry),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(telemetry.connectCalls, 1);
    expect(find.text('—'), findsOneWidget);

    telemetry.emit(21.5);
    await tester.pumpAndSettle();

    expect(find.text('21.5 °C'), findsOneWidget);
    expect(find.text('Дані надходять у реальному часі'), findsOneWidget);
  });

  testWidgets('втрата мережі після входу показує плашку', (tester) async {
    final FakeConnectivityMonitor network = FakeConnectivityMonitor();
    final FakeTelemetrySource telemetry = FakeTelemetrySource();

    await tester.pumpWidget(
      wrap(
        DashboardScreen(
          deps: depsWith(network: network, telemetry: telemetry),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Немає з’єднання'), findsNothing);

    network.emit(false);
    await tester.pumpAndSettle();

    expect(find.textContaining('Немає з’єднання'), findsOneWidget);
    expect(find.text('Офлайн: показано останнє значення'), findsOneWidget);
  });

  testWidgets('логін без інтернету блокується повідомленням', (tester) async {
    final FakeConnectivityMonitor network = FakeConnectivityMonitor(
      online: false,
    );

    await tester.pumpWidget(
      wrap(
        LoginScreen(
          deps: depsWith(network: network, telemetry: FakeTelemetrySource()),
        ),
      ),
    );

    await tester.enterText(find.byType(TextFormField).first, 'mk@lpnu.ua');
    await tester.enterText(find.byType(TextFormField).last, 'secret123');
    await tester.tap(find.text('Увійти'));
    await tester.pumpAndSettle();

    expect(
      find.text('Немає з’єднання з інтернетом — вхід заблоковано.'),
      findsOneWidget,
    );
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
