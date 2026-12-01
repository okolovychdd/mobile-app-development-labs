import 'package:flutter_test/flutter_test.dart';
import 'package:iot_home/lab1_counter.dart';
import 'package:iot_home/screens/counter_screen.dart';
import 'package:material_ui/material_ui.dart';

/// Значення лічильника з віджета за ключем.
String counterText(WidgetTester tester) {
  final Text widget = tester.widget<Text>(
    find.byKey(const Key('counter-value')),
  );
  return widget.data ?? '';
}

Future<void> enter(WidgetTester tester, String value) async {
  await tester.enterText(find.byKey(const Key('counter-input')), value);
  await tester.tap(find.text('Застосувати'));
  await tester.pump();
}

void main() {
  testWidgets('стартовий стан — нуль', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CounterScreen()));
    expect(counterText(tester), '0');
  });

  testWidgets('додає введене число', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CounterScreen()));
    await enter(tester, '7');
    expect(counterText(tester), '7');
    await enter(tester, '5');
    expect(counterText(tester), '12');
  });

  testWidgets('від’ємне число зменшує лічильник', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CounterScreen()));
    await enter(tester, '10');
    await enter(tester, '-4');
    expect(counterText(tester), '6');
  });

  testWidgets('«Avada Kedavra» обнуляє лічильник', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CounterScreen()));
    await enter(tester, '42');
    await enter(tester, kResetCommand);
    expect(counterText(tester), '0');
  });

  testWidgets('некоректне введення не змінює лічильник', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CounterScreen()));
    await enter(tester, '3');
    await enter(tester, 'abc');
    expect(counterText(tester), '3');
    expect(find.textContaining('не ціле число'), findsWidgets);
  });

  testWidgets('дробове число відхиляється', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CounterScreen()));
    await enter(tester, '1.5');
    expect(counterText(tester), '0');
  });
}
