import 'package:material_ui/material_ui.dart';
import 'package:my_flashlight_plugin/my_flashlight_plugin.dart';

/// Прихований тригер (Easter egg): довге натискання на аватар профілю
/// перемикає ліхтарик через [MyFlashlightPlugin].
///
/// Плагін повертає [FlashlightUnavailableException] на непідтримуваних
/// платформах і пристроях без спалаху — тут ця помилка перетворюється на
/// діалог, тому застосунок не падає.
class FlashlightEasterEgg extends StatelessWidget {
  const FlashlightEasterEgg({required this.child, this.onTap, super.key});

  final Widget child;

  /// Звичайне натискання (перехід у профіль). Довге — ліхтарик.
  final VoidCallback? onTap;

  Future<void> _toggle(BuildContext context) async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    try {
      final bool isOn = await MyFlashlightPlugin.toggle();
      messenger.showSnackBar(
        SnackBar(
          content: Text(isOn ? 'Ліхтарик увімкнено ✨' : 'Ліхтарик вимкнено'),
        ),
      );
    } on FlashlightUnavailableException catch (error) {
      if (!context.mounted) {
        return;
      }
      await showDialog<void>(
        context: context,
        builder: (BuildContext dialogContext) => AlertDialog(
          title: const Text('Ліхтарик недоступний'),
          content: Text(error.message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      onLongPress: () => _toggle(context),
      child: child,
    );
  }
}
