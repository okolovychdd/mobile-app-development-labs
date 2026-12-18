import 'dart:async';

import 'package:iot_home/domain/models/telemetry.dart';
import 'package:iot_home/domain/services/telemetry_source.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

/// MQTT-джерело телеметрії: підписка на топік брокера HiveMQ.
///
/// Уся робота з протоколом ізольована тут: віджети отримують лише потік
/// значень із [temperatureStream] і не знають про `mqtt_client`.
class MqttTelemetrySource implements TelemetrySource {
  MqttTelemetrySource({
    this.host = 'broker.hivemq.com',
    this.port = 1883,
    this.topic = 'sensor/temperature',
    String? clientId,
  }) : clientId =
           clientId ?? 'iot_home_${DateTime.now().millisecondsSinceEpoch}';

  final String host;
  final int port;
  final String topic;
  final String clientId;

  final StreamController<double> _controller =
      StreamController<double>.broadcast();
  MqttServerClient? _client;
  StreamSubscription<List<MqttReceivedMessage<MqttMessage>>>? _subscription;

  @override
  Stream<double> get temperatureStream => _controller.stream;

  @override
  bool get isConnected =>
      _client?.connectionStatus?.state == MqttConnectionState.connected;

  @override
  Future<void> connect() async {
    if (_client != null) {
      return;
    }
    final MqttServerClient client =
        MqttServerClient.withPort(host, clientId, port)
          ..logging(on: false)
          ..keepAlivePeriod = 20
          ..autoReconnect = true
          ..connectionMessage = MqttConnectMessage()
              .withClientIdentifier(clientId)
              .startClean()
              .withWillQos(MqttQos.atMostOnce);
    _client = client;
    try {
      await client.connect();
    } on Exception {
      client.disconnect();
      _client = null;
      return;
    }
    if (!isConnected) {
      return;
    }
    client.subscribe(topic, MqttQos.atMostOnce);
    _subscription = client.updates?.listen(_handleMessages);
  }

  void _handleMessages(List<MqttReceivedMessage<MqttMessage>> messages) {
    for (final MqttReceivedMessage<MqttMessage> message in messages) {
      final MqttPublishMessage publish = message.payload as MqttPublishMessage;
      final String payload = MqttPublishPayload.bytesToStringAsString(
        publish.payload.message,
      );
      final Telemetry? parsed = Telemetry.tryParse(payload, topic: topic);
      if (parsed != null && !_controller.isClosed) {
        _controller.add(parsed.value);
      }
    }
  }

  @override
  Future<void> dispose() async {
    await _subscription?.cancel();
    _subscription = null;
    _client?.disconnect();
    _client = null;
    if (!_controller.isClosed) {
      await _controller.close();
    }
  }
}
