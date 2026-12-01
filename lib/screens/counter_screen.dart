import 'package:iot_home/lab1_counter.dart';
import 'package:material_ui/material_ui.dart';

/// Екран лічильника: поле введення, стан і повідомлення про помилку.
class CounterScreen extends StatefulWidget {
  const CounterScreen({super.key});

  @override
  State<CounterScreen> createState() => _CounterScreenState();
}

class _CounterScreenState extends State<CounterScreen> {
  final TextEditingController _controller = TextEditingController();
  int _counter = 0;
  String? _error;
  String _hint = 'Введіть ціле число, наприклад 5 або -3';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Обробка введення: єдина точка, де змінюється стан.
  void _apply() {
    final String raw = _controller.text.trim();

    if (raw.isEmpty) {
      _reject('Порожнє поле — введіть число');
      return;
    }

    if (raw == kResetCommand) {
      setState(() {
        _counter = 0;
        _error = null;
        _hint = 'Лічильник обнулено командою «$kResetCommand»';
      });
      _controller.clear();
      _notify('Лічильник обнулено');
      return;
    }

    final int? value = int.tryParse(raw);
    if (value == null) {
      _reject('«$raw» — не ціле число. Лічильник не змінено');
      return;
    }

    setState(() {
      _counter += value;
      _error = null;
      _hint = value >= 0 ? 'Додано $value' : 'Віднято ${-value}';
    });
    _controller.clear();
    _notify(_hint);
  }

  /// Невалідне введення: стан не чіпаємо, показуємо помилку.
  void _reject(String message) {
    setState(() {
      _error = message;
      _hint = 'Лічильник не змінено';
    });
    _notify(message);
  }

  void _notify(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Лічильник · ЛР1')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Поточне значення',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$_counter',
                    key: const Key('counter-value'),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.displayMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: _counter == 0
                          ? theme.colorScheme.onSurface
                          : theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    key: const Key('counter-input'),
                    controller: _controller,
                    autofocus: true,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _apply(),
                    decoration: InputDecoration(
                      labelText: 'Число або команда',
                      errorText: _error,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _apply,
                    child: const Text('Застосувати'),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _hint,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
