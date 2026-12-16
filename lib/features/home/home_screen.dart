// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/services/mqtt_service.dart';
import '../../core/services/network_service.dart';
import '../../domain/models/sensor_model.dart';
import '../../domain/models/user_model.dart';
import '../../domain/repositories/i_auth_repository.dart';
import '../../domain/repositories/i_sensor_repository.dart';
import '../auth/login_screen.dart';
import 'profile_screen.dart';
import 'sensor_form_dialog.dart';
import 'sensor_tile.dart';

class HomeScreen extends StatefulWidget {
  final UserModel user;
  final IAuthRepository authRepository;
  final ISensorRepository sensorRepository;

  const HomeScreen({
    super.key,
    required this.user,
    required this.authRepository,
    required this.sensorRepository,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<SensorModel>> _sensorsFuture;

  @override
  void initState() {
    super.initState();
    _sensorsFuture = widget.sensorRepository.getSensors();
  }

  void _refreshSensors() {
    setState(() {
      _sensorsFuture = widget.sensorRepository.getSensors();
    });
  }

  Future<void> _handleSaveSensor({SensorModel? existing}) async {
    final result = await showSensorFormDialog(context, existing: existing);
    if (result == null) return;
    if (existing == null) {
      await widget.sensorRepository.addSensor(result);
    } else {
      await widget.sensorRepository.updateSensor(result);
    }
    _refreshSensors();
  }

  Future<void> _confirmLogout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Підтвердження виходу'),
        content: const Text('Ви дійсно бажаєте вийти?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Скасувати'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Вийти'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      context.read<MqttService>().disconnect();
      await widget.authRepository.logout();
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => LoginScreen(
            authRepository: widget.authRepository,
            sensorRepository: widget.sensorRepository,
          ),
        ),
        (_) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final network = context.watch<NetworkService>();
    final mqtt = context.watch<MqttService>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('GreenPulse IoT'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Оновити з API',
            onPressed: _refreshSensors,
          ),
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProfileScreen(
                  user: widget.user,
                  authRepository: widget.authRepository,
                  sensorRepository: widget.sensorRepository,
                ),
              ),
            ),
          ),
          IconButton(icon: const Icon(Icons.logout), onPressed: _confirmLogout),
        ],
      ),
      body: Column(
        children: [
          if (!network.isOnline)
            Container(
              width: double.infinity,
              color: Colors.red.shade700,
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              child: const Text(
                'Офлайн-режим: завантажено локальний кеш даних.',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          Card(
            margin: const EdgeInsets.all(12),
            color: Colors.green.shade50,
            child: ListTile(
              leading: Icon(
                Icons.sensors,
                color: mqtt.isConnected ? Colors.green : Colors.grey,
              ),
              title: const Text('MQTT (${MqttService.topic})'),
              subtitle: Text(mqtt.connectionStatusText),
              trailing: Text(
                mqtt.latestTemperature,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<SensorModel>>(
              future: _sensorsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Помилка: ${snapshot.error}'));
                }
                final sensors = snapshot.data ?? [];
                if (sensors.isEmpty) {
                  return const Center(child: Text('Список датчиків порожній'));
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: sensors.length,
                  itemBuilder: (_, i) {
                    final s = sensors[i];
                    return SensorTile(
                      sensor: s,
                      onTogglePump: () async {
                        await widget.sensorRepository.updateSensor(
                          s.copyWith(isPumpActive: !s.isPumpActive),
                        );
                        _refreshSensors();
                      },
                      onEdit: () => _handleSaveSensor(existing: s),
                      onDelete: () async {
                        await widget.sensorRepository.deleteSensor(s.id);
                        _refreshSensors();
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _handleSaveSensor(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
