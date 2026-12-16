import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

class MqttService extends ChangeNotifier {
  static const String broker = '63.188.224.164';
  static const String topic = 'greenpulse/sensor/temperature';

  MqttServerClient? _client;
  StreamSubscription<List<MqttReceivedMessage<MqttMessage>>>? _subscription;

  bool _isConnected = false;
  String _latestTemperature = '-- °C';
  String _connectionStatusText = 'Відключено';

  bool get isConnected => _isConnected;
  String get latestTemperature => _latestTemperature;
  String get connectionStatusText => _connectionStatusText;

  Future<void> connect() async {
    if (_isConnected) return;

    final clientId = 'greenpulse_flutter_${Random().nextInt(100000)}';
    _client = MqttServerClient(broker, clientId)
      ..port = 1883
      ..logging(on: false)
      ..keepAlivePeriod = 20
      ..onDisconnected = _onDisconnected
      ..onConnected = _onConnected;

    _client!.connectionMessage = MqttConnectMessage()
        .withClientIdentifier(clientId)
        .startClean()
        .withWillQos(MqttQos.atMostOnce);

    _connectionStatusText = 'Підключення...';
    notifyListeners();

    try {
      await _client!.connect();
      debugPrint('MQTT status: ${_client!.connectionStatus}');
    } catch (e) {
      debugPrint('MQTT error: $e');
      _connectionStatusText = 'Помилка підключення';
      _isConnected = false;
      _client?.disconnect();
      notifyListeners();
      return;
    }

    if (_client!.connectionStatus?.state == MqttConnectionState.connected) {
      _client!.subscribe(topic, MqttQos.atMostOnce);
      _subscription = _client!.updates?.listen(_onMessageReceived);
    }
  }

  void _onConnected() {
    _isConnected = true;
    _connectionStatusText = 'Підключено ($broker)';
    notifyListeners();
  }

  void _onDisconnected() {
    _isConnected = false;
    _connectionStatusText = 'Відключено від брокера';
    notifyListeners();
  }

  void _onMessageReceived(List<MqttReceivedMessage<MqttMessage>> messages) {
    final recMess = messages[0].payload as MqttPublishMessage;
    final payload = MqttPublishPayload.bytesToStringAsString(
      recMess.payload.message,
    );
    _latestTemperature = payload.contains('°') ? payload : '$payload °C';
    notifyListeners();
  }

  void disconnect() {
    _subscription?.cancel();
    _subscription = null;
    _client?.disconnect();
    _isConnected = false;
    notifyListeners();
  }

  @override
  void dispose() {
    disconnect();
    super.dispose();
  }
}
