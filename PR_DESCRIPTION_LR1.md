# ЛР1 — лічильник з валідацією введення (Flutter)

## Що зроблено

Застосунок-лічильник, що демонструє реактивне оновлення UI через `StatefulWidget` +
`setState()`, обробку введення та валідацію.

### Логіка (з методички, п. 2)

| Введення | Результат |
|---|---|
| ціле число (`7`, `-4`) | лічильник змінюється на це число |
| `Avada Kedavra` (точно) | лічильник обнуляється |
| порожнє поле, текст, дробове (`1.5`), спецсимволи | помилка: лічильник **не** змінюється, показується повідомлення |

Реалізація — `lib/screens/counter_screen.dart`: єдина точка зміни стану `_apply()`,
невалідне введення йде в `_reject()` (стан не чіпається), зворотний зв'язок — `errorText`
у полі + `SnackBar`.

### Структура

```
lib/main.dart                 4   runApp(CounterApp)
lib/lab1_counter.dart        30   корінь застосунку, kResetCommand
lib/screens/counter_screen.dart 136  екран + стан + валідація
test/counter_test.dart        тести на всі три сценарії
.github/workflows/validation.yaml  CI: format + analyze + test
```

## Перевірки

```
flutter analyze          → No issues found          (лінтер з шаблону, 80 символів/рядок)
dart format --set-exit-if-changed lib test → без змін
flutter test             → All tests passed (6)
flutter build web        → OK (використано лише для скріншотів, web/ не комітиться)
```

Тести покривають: стартовий стан, додавання `7` і `5` (→12), від'ємне `-4`,
`Avada Kedavra` (→0), `abc` (стан не змінюється), `1.5` (відхилено).

## Скріншоти

`docs/screens/lab1_01_start.png` … `lab1_05_reset.png` — старт, +7, +5, помилка
валідації, після `Avada Kedavra`.

## Виконав

Околович Михайло-Данило, група КБ-308.
