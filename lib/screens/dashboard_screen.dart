import 'package:iot_home/app/app_routes.dart';
import 'package:iot_home/app/app_theme.dart';
import 'package:iot_home/app/dependencies.dart';
import 'package:iot_home/data/mock_data.dart';
import 'package:iot_home/domain/models/device.dart';
import 'package:iot_home/domain/models/user.dart';
import 'package:iot_home/widgets/device_form_dialog.dart';
import 'package:iot_home/widgets/device_grid.dart';
import 'package:iot_home/widgets/metrics_row.dart';
import 'package:iot_home/widgets/section_header.dart';
import 'package:iot_home/widgets/telemetry_panel.dart';
import 'package:iot_home/widgets/weather_summary.dart';
import 'package:material_ui/material_ui.dart';

/// Головний екран: показники + CRUD пристроїв через репозиторій.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({required this.deps, super.key});

  final AppDependencies deps;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<Device> _devices = const <Device>[];
  User? _user;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final List<Device> items = await widget.deps.deviceRepository.load();
      final User? user = await widget.deps.authRepository.currentUser();
      if (!mounted) {
        return;
      }
      setState(() {
        _devices = items;
        _user = user;
      });
    } on Exception {
      if (mounted) {
        setState(() => _error = 'Не вдалось завантажити пристрої');
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _create() async {
    final Device? created = await showDeviceFormDialog(context);
    if (created == null) {
      return;
    }
    final List<Device> next = await widget.deps.deviceRepository.add(created);
    if (mounted) {
      setState(() => _devices = next);
    }
  }

  Future<void> _open(Device device) async {
    await Navigator.pushNamed(context, AppRoutes.device, arguments: device);
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final String greeting = _user == null
        ? 'Вітаємо'
        : 'Вітаємо, ${_user!.name.split(' ').first}';

    return Scaffold(
      appBar: AppBar(
        titleSpacing: AppSpacing.lg,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(greeting, style: theme.textTheme.titleMedium),
            Text(MockData.homeName, style: theme.textTheme.bodySmall),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Оновити',
            onPressed: _loading ? null : _reload,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Профіль',
            onPressed: () => Navigator.pushNamed(context, AppRoutes.profile),
            icon: const CircleAvatar(
              radius: 16,
              child: Text('М', style: TextStyle(fontSize: 13)),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _create,
        icon: const Icon(Icons.add),
        label: const Text('Пристрій'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _reload,
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: [
                  TelemetryPanel(deps: widget.deps),
                  const SizedBox(height: AppSpacing.md),
                  WeatherSummary(repository: widget.deps.weatherRepository),
                  const SizedBox(height: AppSpacing.xl),
                  const MetricsRow(metrics: MockData.metrics),
                  const SizedBox(height: AppSpacing.xl),
                  SectionHeader(title: 'Пристрої (${_devices.length})'),
                  const SizedBox(height: AppSpacing.sm),
                  if (_error != null)
                    Text(
                      _error!,
                      style: const TextStyle(color: AppColors.danger),
                    ),
                  DeviceGrid(devices: _devices, onSelect: _open),
                ],
              ),
            ),
    );
  }
}
