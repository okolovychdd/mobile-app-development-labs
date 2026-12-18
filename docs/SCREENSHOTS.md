# Як знімати скріншоти та відео для ЛР

## 1. Скріншот з Android-телефона (найкращий доказ)

```bash
flutter devices                       # знайти id пристрою
flutter run -d <device_id>            # запустити застосунок
```

Далі або кнопками телефона (Power + Volume Down), або через adb:

```bash
adb exec-out screencap -p > docs/screens/lab4_01_dashboard.png
```

## 2. Відео (вимога ЛР2, ЛР4–ЛР7)

Запис екрана з телефона одним рядком (до 3 хвилин, звук не пишеться):

```bash
adb shell screenrecord --time-limit 120 /sdcard/lab7_flashlight.mp4
# ... у цей час робиш дії в застосунку ...
adb pull /sdcard/lab7_flashlight.mp4 docs/
```

Що має бути у відео по лабах:

| ЛР | Сценарій запису |
|---|---|
| 2 | навігація між 5 екранами + поворот/планшет |
| 3 | невдала реєстрація (валідація), успішна, логін, CRUD, перезапуск (дані збереглись) |
| 4 | перезапуск → автологін; «Вийти» → діалог; `mosquitto_pub -h broker.hivemq.com -t sensor/temperature -m '{"value": 23.5"}'` → картка оновлюється; вимкнення Wi-Fi → червона плашка |
| 5 | завантаження погоди онлайн; вимкнути інтернет → оновити → картка «з кешу» |
| 6 | те саме, що ЛР3, але видно, що UI не тримає стан (перевірка через DevTools зайве) |
| 7 | **реальний Android-телефон**: довге натискання на аватар → фізично вмикається ліхтарик; друге відео — емулятор/iOS → діалог «Ліхтарик недоступний» |

## 3. Скріншоти без телефона (web-збірка)

Так зроблені `docs/screens/lab4_01_dashboard_online.png` і
`docs/screens/lab7_01_unsupported_dialog.png`:

```bash
flutter build web --release
cd build/web && python -m http.server 8099 --bind 127.0.0.1
```

Далі в Chrome: `F12` → іконка телефона (Toggle device toolbar) → 390×844 →
`http://127.0.0.1:8099`. Щоб не реєструватись щоразу, можна підсіяти сесію
в LocalStorage (ключі `flutter.auth_users`, `flutter.auth_session_user_id`;
пароль зберігається як `sha256("mochi:<email>|<password>")`).

Діалог плагіна на web: довге натискання мишею на аватар у AppBar (1 секунда) —
на web/iOS нативної частини немає, тому з'являється «Ліхтарик недоступний».

## 4. Куди це дівати

1. Файли — у репозиторій: `docs/screens/labN_XX_назва.png`, відео — у `docs/`
   (або посиланням на Google Drive, якщо файл важкий).
2. У **коментар до PR** кожної лаби: посилання на файл + 1–2 вбудовані
   скріншоти:
   `![dashboard](docs/screens/lab4_01_dashboard_online.png)`
3. У GDrive-документ з лабораторними — колонка «PR» і колонка «Демо»
   (посилання на відео).

## 5. Що вже є в репозиторії

- ЛР1: `lab1_01_start.png` … `lab1_05_reset.png`
- ЛР2: `phone_*.png`, `tablet_*.png`, `docs/navigation.gif`
- ЛР3: `lab3_01_login_validation.png`, `lab3_02_register_validation.png`
- ЛР4: `lab4_01_dashboard_online.png` (MQTT-картка + погода на телефонному вюпорті)
- ЛР7: `lab7_01_unsupported_dialog.png` (graceful degradation на непідтримуваній платформі)

ЛР5 (кеш) і ЛР6 поки без скріншотів: на web-збірці стан кешу підміняється
HTTP-кешем браузера, тому ці два краще знімати на телефоні (п. 1–2).
