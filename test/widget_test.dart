import 'package:flutter_test/flutter_test.dart';
import 'package:iot_home/app/app_theme.dart';
import 'package:iot_home/app/dependencies.dart';
import 'package:iot_home/data/storage/memory_key_value_store.dart';
import 'package:iot_home/screens/dashboard_screen.dart';
import 'package:iot_home/screens/login_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fakes.dart';

AppDependencies buildDeps({
  FakeConnectivityMonitor? network,
  FakeTelemetrySource? telemetry,
  FakeWeatherRepository? weather,
}) {
  return AppDependencies.withStore(
    MemoryKeyValueStore(),
    connectivityMonitor: network ?? FakeConnectivityMonitor(),
    telemetrySource: telemetry ?? FakeTelemetrySource(),
    weatherRepository: weather ?? FakeWeatherRepository(),
  );
}

Widget wrap(Widget child) => MaterialApp(theme: AppTheme.light, home: child);

void main() {
  testWidgets('екран входу показує поля та кнопку', (tester) async {
    await tester.pumpWidget(wrap(LoginScreen(deps: buildDeps())));

    expect(find.text('Вхід до розумного дому'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Пароль'), findsOneWidget);
    expect(find.text('Увійти'), findsOneWidget);
  });

  testWidgets('невалідний email блокує вхід і показує помилку', (tester) async {
    await tester.pumpWidget(wrap(LoginScreen(deps: buildDeps())));
    await tester.enterText(find.byType(TextFormField).first, 'not-an-email');
    await tester.enterText(find.byType(TextFormField).last, 'secret123');
    await tester.tap(find.text('Увійти'));
    await tester.pumpAndSettle();

    expect(find.text('Email має містити @ та домен'), findsOneWidget);
  });

  testWidgets('дашборд читає пристрої зі сховища', (tester) async {
    await tester.pumpWidget(wrap(DashboardScreen(deps: buildDeps())));
    await tester.pumpAndSettle();

    expect(find.text('Пристрої (6)'), findsOneWidget);
    expect(find.text('Стельова лампа'), findsOneWidget);
  });

  for (final Size size in const [Size(320, 640), Size(834, 1112)]) {
    testWidgets('дашборд без overflow на ${size.width.toInt()}dp', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(wrap(DashboardScreen(deps: buildDeps())));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.textContaining('Пристрої'), findsOneWidget);
    });
  }
}
