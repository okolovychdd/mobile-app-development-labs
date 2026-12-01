import 'package:iot_home/app/app_theme.dart';
import 'package:iot_home/domain/models/device.dart';
import 'package:iot_home/widgets/device_card.dart';
import 'package:material_ui/material_ui.dart';

/// Адаптивна сітка пристроїв: 1–3 колонки залежно від ширини.
class DeviceGrid extends StatelessWidget {
  const DeviceGrid({required this.devices, required this.onSelect, super.key});

  final List<Device> devices;
  final ValueChanged<Device> onSelect;

  int _columnsFor(double width) {
    if (width >= 760) {
      return 3;
    }
    if (width >= 300) {
      return 2;
    }
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: devices.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: _columnsFor(constraints.maxWidth),
            mainAxisSpacing: AppSpacing.md,
            crossAxisSpacing: AppSpacing.md,
            mainAxisExtent: 158,
          ),
          itemBuilder: (context, index) {
            final Device device = devices[index];
            return DeviceCard(device: device, onTap: () => onSelect(device));
          },
        );
      },
    );
  }
}
