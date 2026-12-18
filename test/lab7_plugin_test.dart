import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iot_home/app/dependencies.dart';
import 'package:iot_home/data/storage/memory_key_value_store.dart';
import 'package:iot_home/screens/dashboard_screen.dart';
import 'package:iot_home/widgets/flashlight_easter_egg.dart';
import 'package:my_flashlight_plugin/my_flashlight_plugin.dart';

import 'support/fakes.dart';
import 'support/harness.dart';

AppDependencies _deps() {
  return AppDependencies.withStore(
    MemoryKeyValueStore(),
    connectivityMonitor: FakeConnectivityMonitor(),
    telemetrySource: FakeTelemetrySource(),
    weatherRepository: FakeWeatherRepository(),
  );
}

void main() {
  setUp(() {
    // Нативний канал у тестах не підключений: імітуємо відповідь пристрою
    // без спалаху, щоб перевірити обробку помилки на боці застосунку.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          MyFlashlightPlugin.channel,
          (MethodCall call) async => throw PlatformException(
            code: 'NO_FLASH',
            message: 'Пристрій не має спалаху камери.',
          ),
        );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(MyFlashlightPlugin.channel, null);
  });

  testWidgets('довге натискання на аватар показує діалог, а не крашить', (
    tester,
  ) async {
    await tester.pumpWidget(wrapScreens(_deps(), const DashboardScreen()));
    await tester.pumpAndSettle();

    expect(find.byType(FlashlightEasterEgg), findsOneWidget);

    await tester.longPress(find.byType(FlashlightEasterEgg));
    await tester.pumpAndSettle();

    // У тестовому середовищі нативний канал відсутній → плагін кидає
    // FlashlightUnavailableException, застосунок показує діалог.
    expect(find.text('Ліхтарик недоступний'), findsOneWidget);
    expect(find.textContaining('спалаху'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('плагін не підтримується поза Android', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    expect(MyFlashlightPlugin.isSupported, isFalse);
    await expectLater(
      MyFlashlightPlugin.toggle(),
      throwsA(isA<FlashlightUnavailableException>()),
    );
    debugDefaultTargetPlatformOverride = null;
  });
}
