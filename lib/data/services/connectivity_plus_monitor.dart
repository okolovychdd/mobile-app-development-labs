import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:iot_home/domain/services/connectivity_monitor.dart';

/// Реалізація [ConnectivityMonitor] на базі пакета `connectivity_plus`.
///
/// Пакет є плагіном: він містить нативний код для Android та iOS, тому
/// у тестах підставляється [FakeConnectivityMonitor] із тим самим контрактом.
class ConnectivityPlusMonitor implements ConnectivityMonitor {
  ConnectivityPlusMonitor({Connectivity? connectivity})
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  @override
  Future<bool> checkOnline() async {
    final List<ConnectivityResult> results = await _connectivity
        .checkConnectivity();
    return _isOnline(results);
  }

  @override
  Stream<bool> get onStatusChanged =>
      _connectivity.onConnectivityChanged.map(_isOnline);

  bool _isOnline(List<ConnectivityResult> results) =>
      results.any((ConnectivityResult item) => item != ConnectivityResult.none);
}
