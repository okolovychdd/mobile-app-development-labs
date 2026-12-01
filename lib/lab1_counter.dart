import 'package:iot_home/screens/counter_screen.dart';
import 'package:material_ui/material_ui.dart';

/// Магічна команда, яка обнуляє лічильник.
const String kResetCommand = 'Avada Kedavra';

/// ЛР1 — корінь застосунку з лічильником.
///
/// Логіка (з методички):
/// * ціле число — лічильник збільшується на це число (можна від'ємне);
/// * «Avada Kedavra» — лічильник обнуляється;
/// * будь-що інше — помилка, лічильник не змінюється.
class CounterApp extends StatelessWidget {
  const CounterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Лічильник',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2563EB)),
      ),
      home: const CounterScreen(),
    );
  }
}
