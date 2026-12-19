# Скріншоти та відео для ЛР — покроково

Мета: для кожної лаби в PR має бути видно, що вона реально працює. Скріншоти —
у репозиторії (`docs/screens/`), відео — на Google Drive (посилання в PR-коментарі).

---

## 0. Підготовка (один раз)

### 0.1. Увімкнути режим розробника на телефоні

1. Налаштування → **Про телефон** → 7 разів тапнути **Номер збірки**.
2. Налаштування → **Для розробників** → увімкнути **Налагодження USB**.

### 0.2. Поставити adb (platform-tools)

1. https://developer.android.com/tools/releases/platform-tools → **Download SDK
   Platform-Tools for Windows**.
2. Розпакувати, наприклад, у `D:\tools\platform-tools`.
3. Додати папку в `PATH` або запускати `D:\tools\platform-tools\adb.exe`.

Перевірка — у **git-bash** (не в PowerShell, той псує бінарний вивід):

```bash
adb version
adb devices          # після підключення телефона по USB
```

На телефоні з'явиться «Дозволити налагодження USB?» → **Дозволити**.

### 0.3. Перевірити, що Flutter бачить телефон

```bash
cd /d/rmd/app
flutter devices
```

Має бути рядок типу `SM_G991B (mobile) • R58M… • android-arm64 • Android 14`.
Якщо ні — `flutter doctor` покаже, чого не хватає (Android SDK / USB-драйвери).

---

## 1. Скріншоти

### 1.1. З телефона (найшвидше)

Кнопки **Power + Volume Down** → файл у `Pictures/Screenshots`. Перекинути на
комп'ютер: USB (режим «Передача файлів»), Telegram «Собі», Google Drive.

### 1.2. Через adb (одразу в потрібну папку)

```bash
cd /d/rmd/app
adb exec-out screencap -p > docs/screens/lab4_01_dashboard.png
```

`exec-out` (а не `shell`) обов'язковий, інакше файл зіпсується переводами рядків.

### 1.3. З емулятора (вже налаштований на цій машині)

SDK і JDK лежать на **D:** (`D:\Android\Sdk`, `D:\Android\jdk`), AVD —
`pixel6_api36` (Android 16 / API 36). Запуск:

```bash
export ANDROID_HOME="D:\Android\Sdk"
"$ANDROID_HOME/emulator/emulator.exe" -avd pixel6_api36 &
"$ANDROID_HOME/platform-tools/adb.exe" wait-for-device
adb exec-out screencap -p > docs/screens/lab4_01_dashboard.png
```

Поставити застосунок на емулятор:

```bash
flutter build apk --debug
adb install -r build/app/outputs/flutter-apk/app-debug.apk
adb shell am start -n com.example.iot_home/.MainActivity
```

Скріншот `docs/screens/emulator_01_login.png` знятий саме так.

### 1.4. Імена файлів

```
docs/screens/lab<N>_<номер>_<що видно>.png
lab4_01_dashboard_autologin.png
lab4_02_logout_dialog.png
lab5_01_weather_from_cache.png
lab7_01_flashlight_on.png
```

---

## 2. Відео

### 2.1. Запис екрана телефона через adb

```bash
adb shell screenrecord --bit-rate 8000000 --time-limit 180 /sdcard/lab4.mp4
# у цей час виконуєш сценарій лаби на телефоні
adb pull /sdcard/lab4.mp4 docs/
adb shell rm /sdcard/lab4.mp4
```

Обмеження: до 3 хвилин, без звуку; на деяких прошивках не пишеться (тоді п. 2.2).

### 2.2. Без adb

- Вбудований рекордер: шторка → **Запис екрана** (Samsung/Xiaomi/Pixel мають).
- Емулятор/десктоп: **Win + G** (Xbox Game Bar) або OBS.

### 2.3. Відео не комітимо в git

Файли > 50 МБ ламають репозиторій. Заливаєш на Google Drive → «Поділитися» →
«Будь-хто з посиланням може переглядати» → посилання в PR.

---

## 3. Сценарії запису по лабах

| ЛР | Що має бути видно |
|---|---|
| 2 | навігація між 5 екранами, поворот/планшет, відсутність overflow |
| 3 | невдала реєстрація (валідація) → успішна → логін → додавання/редагування/видалення пристрою → перезапуск застосунку (дані збереглися) |
| 4 | перезапуск → одразу дашборд (автологін); «Вийти» → діалог → «Скасувати» (лишились) → «Вийти» (вийшли); прийом MQTT (п. 3.1); вимкнув Wi-Fi → червона плашка, увімкнув → зникла |
| 5 | онлайн: погода завантажилась → авіарежим → «оновити» на картці погоди → «з кешу — мережа недоступна» → перезапуск в авіарежимі → дані на екрані |
| 6 | той самий CRUD + зміна імені в профілі; озвучити, що стан живе в кубітах, а не в `setState` |
| 7 | **реальний телефон зі спалахом**: довге натискання на аватар → фізично вмикається ліхтарик → ще раз → вимикається; **друге відео**: емулятор/web → діалог «Ліхтарик недоступний» |

### 3.1. Відправка MQTT без локального брокера

**Варіант А — HiveMQ Web Client:**

1. https://www.hivemq.com/demos/websocket-client/
2. **Connect** → Host `broker.hivemq.com`, Port `8884`, без логіна.
3. **Publish** → Topic `sensor/temperature` → Message `{"value": 23.5}` → **Publish**.
4. На телефоні картка «Температура (MQTT)» показує `23.5 °C` і зелений статус
   «Дані надходять у реальному часі». Повторити 2–3 рази з різними значеннями.

**Варіант Б — Python (paho-mqtt):**

```bash
pip install paho-mqtt
python - <<'PY'
import random, time
import paho.mqtt.publish as publish

for _ in range(30):
    value = 20 + random.random() * 5
    publish.single(
        "sensor/temperature",
        '{"value": %.1f}' % value,
        hostname="broker.hivemq.com",
    )
    time.sleep(2)
PY
```

Топік і брокер зашиті в `lib/data/services/mqtt_telemetry_source.dart`.

### 3.2. ЛР7: якщо на реальному телефоні пише «Пристрій не має спалаху»

1. Закрий застосунки камери/ліхтарика — деякі телефони блокують `setTorchMode`,
   поки камера зайнята.
2. Переконайся, що це телефон зі спалахом (не планшет).
3. Якщо все одно `NO_FLASH` — знімай на іншому Android-телефоні: плагін
   перевіряє `PackageManager.FEATURE_CAMERA_FLASH` і `FLASH_INFO_AVAILABLE`.

---

## 4. Куди це покласти

### 4.1. У репозиторій

```bash
cd /d/rmd/app
cp /path/to/screenshot.png docs/screens/lab4_01_dashboard.png
git add docs/screens
git commit -m "docs(lab4): скріншоти та відео-демонстрація"
git push origin main
```

### 4.2. У коментар до PR

Кожна лаба — окремий PR (#2 … #7). Відкрий PR → **Comment** → вставити:

```markdown
### Демонстрація

![автологін](docs/screens/lab4_01_dashboard_autologin.png)
![вихід](docs/screens/lab4_02_logout_dialog.png)

Відео: https://drive.google.com/… (автологін, діалог виходу, MQTT, вимкнення Wi-Fi)
```

Посилання: `https://github.com/okolovychdd/mobile-app-development-labs/pull/<N>`,
N = 2…7; плагін — `https://github.com/okolovychdd/my_flashlight_plugin`.

### 4.3. У GDrive-документ з лабораторними

Дві колонки: **PR** (посилання з п. 4.2) і **Демо** (посилання на відео/скріншоти).
Для ЛР7 — окремий рядок із посиланням на репозиторій плагіна.

---

## 5. Скріншоти без телефона (web-збірка)

Так зроблені `lab4_01_dashboard_online.png` і `lab7_01_unsupported_dialog.png`.

```bash
cd /d/rmd/app
flutter build web --release
cd build/web && python -m http.server 8099 --bind 127.0.0.1
```

Chrome → `http://127.0.0.1:8099` → F12 → **Toggle device toolbar** → 390×844.

Щоб не реєструватися щоразу, підсій сесію в LocalStorage (Console). Хеш пароля:
`sha256("mochi:<email>|secret123")`.

```js
const email = 'demo@lpnu.ua';
localStorage.setItem('flutter.auth_session_user_id', JSON.stringify('u-1'));
localStorage.setItem('flutter.auth_users', JSON.stringify(JSON.stringify([
  {user: {id: 'u-1', name: 'Михайло Околович', email: email},
   salt: 'mochi:' + email, hash: '<sha256>'}])));
location.reload();
```

Діалог плагіна: затиснути аватар мишею ~1 с — на web нативної частини немає,
тому з'являється «Ліхтарик недоступний».

Обмеження web-збірки: MQTT по TCP не працює (картка показує «Підключення до
брокера…»), стан кешу погоди підміняється HTTP-кешем браузера. Тому MQTT,
офлайн-кеш і ліхтарик знімай на телефоні.

---

## 6. Чек-лист перед здачею

- [ ] 2–3 скріншоти в `docs/screens/labN_*.png` і закомічені
- [ ] відео на Drive, доступ «за посиланням»
- [ ] коментар у PR зі скріншотами + посиланням на відео
- [ ] рядок у GDrive-документі оновлено
- [ ] `flutter analyze --fatal-infos` і `flutter test` зелені (CI на PR)

## 7. Що вже є в репозиторії

- ЛР1: `lab1_01_start.png` … `lab1_05_reset.png`
- ЛР2: `phone_*.png`, `tablet_*.png`, `docs/navigation.gif`
- ЛР3: `lab3_01_login_validation.png`, `lab3_02_register_validation.png`
- ЛР4: `lab4_01_dashboard_online.png`
- ЛР7: `lab7_01_unsupported_dialog.png`

ЛР5 (кеш) і ЛР6 поки без скріншотів: на web-збірці стан кешу підміняється
HTTP-кешем браузера, тому їх краще знімати на телефоні (п. 1–2).
