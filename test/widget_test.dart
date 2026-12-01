import 'package:flutter_test/flutter_test.dart';
import 'package:iot_home/app/app_theme.dart';
import 'package:iot_home/screens/dashboard_screen.dart';
import 'package:iot_home/screens/login_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('екран входу містить поля та кнопку', (tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const LoginScreen()),
    );

    expect(find.text('Вхід до розумного дому'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Пароль'), findsOneWidget);
    expect(find.text('Увійти'), findsOneWidget);
  });

  testWidgets('дашборд показує пристрої', (tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const DashboardScreen()),
    );

    expect(find.text('Пристрої'), findsOneWidget);
    expect(find.text('Стельова лампа'), findsOneWidget);
  });

  // Респонсивність: вузький екран (320dp) і планшет (834dp) без overflow.
  for (final Size size in const [Size(320, 640), Size(834, 1112)]) {
    testWidgets('дашборд без overflow на ${size.width.toInt()}dp', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.light, home: const DashboardScreen()),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Пристрої'), findsOneWidget);
    });
  }
}
