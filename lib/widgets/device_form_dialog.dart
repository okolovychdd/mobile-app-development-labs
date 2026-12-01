import 'package:iot_home/app/app_theme.dart';
import 'package:iot_home/domain/models/device.dart';
import 'package:material_ui/material_ui.dart';

/// Діалог створення/редагування пристрою. Повертає [Device] або `null`.
Future<Device?> showDeviceFormDialog(BuildContext context, {Device? device}) {
  return showDialog<Device>(
    context: context,
    builder: (BuildContext context) => _DeviceFormDialog(device: device),
  );
}

class _DeviceFormDialog extends StatefulWidget {
  const _DeviceFormDialog({this.device});

  final Device? device;

  @override
  State<_DeviceFormDialog> createState() => _DeviceFormDialogState();
}

class _DeviceFormDialogState extends State<_DeviceFormDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _room;
  late DeviceKind _kind;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.device?.name ?? '');
    _room = TextEditingController(text: widget.device?.room ?? '');
    _kind = widget.device?.kind ?? DeviceKind.light;
  }

  @override
  void dispose() {
    _name.dispose();
    _room.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final Device? source = widget.device;
    final Device result = source == null
        ? Device(
            id: 'd${DateTime.now().microsecondsSinceEpoch}',
            name: _name.text.trim(),
            room: _room.text.trim(),
            kind: _kind,
            isOnline: true,
            status: 'Додано вручну',
          )
        : source.copyWith(
            name: _name.text.trim(),
            room: _room.text.trim(),
            kind: _kind,
          );
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final bool isEdit = widget.device != null;
    return AlertDialog(
      title: Text(isEdit ? 'Редагувати пристрій' : 'Новий пристрій'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _name,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Назва'),
              validator: (String? v) =>
                  (v ?? '').trim().isEmpty ? 'Вкажіть назву' : null,
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _room,
              decoration: const InputDecoration(labelText: 'Кімната'),
              validator: (String? v) =>
                  (v ?? '').trim().isEmpty ? 'Вкажіть кімнату' : null,
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<DeviceKind>(
              initialValue: _kind,
              decoration: const InputDecoration(labelText: 'Тип'),
              items: DeviceKind.values
                  .map(
                    (DeviceKind kind) => DropdownMenuItem<DeviceKind>(
                      value: kind,
                      child: Text(kind.label),
                    ),
                  )
                  .toList(),
              onChanged: (DeviceKind? value) {
                if (value != null) {
                  setState(() => _kind = value);
                }
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Скасувати'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(isEdit ? 'Зберегти' : 'Додати'),
        ),
      ],
    );
  }
}
