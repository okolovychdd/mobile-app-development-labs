## ЛР7 — власний нативний плагін (Android/Kotlin) + Easter egg

### Репозиторій плагіна

**[okolovychdd/my_flashlight_plugin](https://github.com/okolovychdd/my_flashlight_plugin)** — окремий
Flutter-плагін, підключений до застосунку git-залежністю:

```yaml
dependencies:
  my_flashlight_plugin:
    git:
      url: https://github.com/okolovychdd/my_flashlight_plugin.git
      ref: main
```

### Нативна частина (Android, Kotlin)

- `CameraManager.setTorchMode(cameraId, isOn)` — без сторонніх бібліотек.
- Перед кожним викликом перевіряються `PackageManager.FEATURE_CAMERA_FLASH`
  та `CameraCharacteristics.FLASH_INFO_AVAILABLE`: пристрій без спалаху
  (планшет, емулятор) отримує `result.error("NO_FLASH", …)` — **без крашу**.
- `CameraAccessException` → `result.error("CAMERA_ERROR", …)`.
- Канал `my_flashlight_plugin/torch`, методи `toggle` та `isAvailable`.
- `AndroidManifest.xml`: `<uses-feature android:name="android.hardware.camera.flash" android:required="false"/>`.

### Graceful degradation

| Платформа / стан | Поведінка |
|---|---|
| Android зі спалахом | ліхтарик перемикається, `toggle()` повертає новий стан |
| Android без спалаху | `NO_FLASH` → `FlashlightUnavailableException` |
| iOS / Web | `MyFlashlightPlugin.isSupported == false`, канал не викликається |
| Нативна частина не підключена | `MissingPluginException` → той самий виняток |

Застосунок ловить `FlashlightUnavailableException` і показує `AlertDialog`
(«Ліхтарик недоступний»), а не падає.

### Інтеграція в застосунок

- Секретний тригер: **довге натискання на аватар у AppBar** дашборда
  (`FlashlightEasterEgg` у `lib/widgets/`).
- Успіх → `SnackBar` «Ліхтарик увімкнено ✨ / вимкнено».
- Помилка → діалог із причиною.
- Уся робота з `MethodChannel` ізольована всередині плагіна: застосунок
  імпортує лише Dart-API `MyFlashlightPlugin`.

### Тести (додано 2, разом 47)

- `FlashlightEasterEgg`: довге натискання на аватар → діалог «Ліхтарик недоступний»,
  виняток не виходить за межі віджета (`tester.takeException() == null`)
- `MyFlashlightPlugin.isSupported` на iOS → `false`, `toggle()` кидає
  `FlashlightUnavailableException`
- у репозиторії плагіна — 3 власні тести на `MethodChannel` (мок каналу):
  iOS-гілка, успішне перемикання, `NO_FLASH` → виняток

Локально: `flutter analyze --fatal-infos` — 0 issues в обох репозиторіях,
`flutter test` — 47/47 (застосунок) і 3/3 (плагін).
