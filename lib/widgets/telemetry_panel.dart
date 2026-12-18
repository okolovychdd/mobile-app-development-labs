import 'dart:async';

import 'package:iot_home/app/app_theme.dart';
import 'package:iot_home/app/dependencies.dart';
import 'package:iot_home/widgets/offline_banner.dart';
import 'package:iot_home/widgets/temperature_card.dart';
import 'package:material_ui/material_ui.dart';

/// Панель телеметрії: плашка стану мережі + живі дані з MQTT.
///
/// Віджет володіє підписками на потоки (`connectivity_plus` і MQTT) та
/// скасовує їх у [dispose] — саме це запобігає витокам пам'яті.
class TelemetryPanel extends StatefulWidget {
  const TelemetryPanel({required this.deps, super.key});

  final AppDependencies deps;

  @override
  State<TelemetryPanel> createState() => _TelemetryPanelState();
}

class _TelemetryPanelState extends State<TelemetryPanel> {
  StreamSubscription<bool>? _networkSub;
  StreamSubscription<double>? _telemetrySub;
  bool _online = true;
  bool _brokerConnected = false;
  double? _value;
  DateTime? _updatedAt;

  @override
  void initState() {
    super.initState();
    unawaited(_init());
  }

  Future<void> _init() async {
    final bool online = await widget.deps.connectivityMonitor.checkOnline();
    if (mounted) {
      setState(() => _online = online);
    }
    _networkSub = widget.deps.connectivityMonitor.onStatusChanged.listen(
      _onNetworkChanged,
    );
    _telemetrySub = widget.deps.telemetrySource.temperatureStream.listen(
      _onTelemetry,
    );
    if (online) {
      await widget.deps.telemetrySource.connect();
    }
    if (mounted) {
      setState(
        () => _brokerConnected = widget.deps.telemetrySource.isConnected,
      );
    }
  }

  void _onNetworkChanged(bool online) {
    if (!mounted) {
      return;
    }
    setState(() => _online = online);
    if (online) {
      unawaited(widget.deps.telemetrySource.connect());
    }
    if (mounted) {
      setState(
        () => _brokerConnected = widget.deps.telemetrySource.isConnected,
      );
    }
  }

  void _onTelemetry(double value) {
    if (!mounted) {
      return;
    }
    setState(() {
      _value = value;
      _updatedAt = DateTime.now();
      _brokerConnected = true;
    });
  }

  @override
  void dispose() {
    unawaited(_networkSub?.cancel());
    unawaited(_telemetrySub?.cancel());
    unawaited(widget.deps.telemetrySource.dispose());
    super.dispose();
  }

  TelemetryStatus get _status {
    if (!_online) {
      return TelemetryStatus.offline;
    }
    if (!_brokerConnected) {
      return TelemetryStatus.connecting;
    }
    return _value == null ? TelemetryStatus.waiting : TelemetryStatus.live;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OfflineBanner(visible: !_online),
        const SizedBox(height: AppSpacing.lg),
        TemperatureCard(value: _value, status: _status, updatedAt: _updatedAt),
      ],
    );
  }
}
