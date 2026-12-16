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
  List<SensorModel> _sensors = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSensors();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.read<NetworkService>().isOnline) {
        context.read<MqttService>().connect();
      }
    });
  }

  Future<void> _loadSensors() async {
    final sensors = await widget.sensorRepository.getSensors();
    if (!mounted) return;
    setState(() {
      _sensors = sensors;
      _isLoading = false;
    });
  }

  Future<void> _togglePump(SensorModel sensor) async {
    final updated = sensor.copyWith(isPumpActive: !sensor.isPumpActive);
    await widget.sensorRepository.updateSensor(updated);
    await _loadSensors();
  }

  Future<void> _deleteSensor(String id) async {
    await widget.sensorRepository.deleteSensor(id);
    await _loadSensors();
  }

  Future<void> _showSensorDialog({SensorModel? existingSensor}) async {
    final nameController =
        TextEditingController(text: existingSensor?.name ?? '');
    final zoneController =
        TextEditingController(text: existingSensor?.zone ?? '');
    final moistureController = TextEditingController(
      text: existingSensor?.moisturePercent.toString() ?? '45.0',
    );
    final formKey = GlobalKey<FormState>();

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          existingSensor == null ? 'Новий датчик' : 'Редагувати датчик',
        ),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Назва датчика'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Введіть назву' : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: zoneController,
                decoration: const InputDecoration(labelText: 'Зона теплиці'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Введіть зону' : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: moistureController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Вологість (%)'),
                validator: (v) {
                  final parsed = double.tryParse(v ?? '');
                  if (parsed == null || parsed < 0 || parsed > 100) {
                    return 'Введіть число від 0 до 100';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Скасувати'),
          ),
          FilledButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              final moisture = int.parse(moistureController.text.trim());

              if (existingSensor == null) {
                final created = SensorModel(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  name: nameController.text.trim(),
                  zone: zoneController.text.trim(),
                  moisturePercent: moisture,
                  isPumpActive: false,
                );
                await widget.sensorRepository.addSensor(created);
              } else {
                final updated = existingSensor.copyWith(
                  name: nameController.text.trim(),
                  zone: zoneController.text.trim(),
                  moisturePercent: moisture,
                );
                await widget.sensorRepository.updateSensor(updated);
              }
              if (ctx.mounted) Navigator.pop(ctx, true);
            },
            child: const Text('Зберегти'),
          ),
        ],
      ),
    );

    if (saved == true) {
      await _loadSensors();
    }
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Підтвердження виходу'),
        content: const Text('Ви дійсно бажаєте вийти з облікового запису?'),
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

    if (shouldLogout == true && context.mounted) {
      context.read<MqttService>().disconnect();
      await widget.authRepository.logout();
      if (!context.mounted) return;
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
            icon: const Icon(Icons.person_outline),
            tooltip: 'Профіль',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProfileScreen(
                    user: widget.user,
                    authRepository: widget.authRepository,
                    sensorRepository: widget.sensorRepository,
                  ),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Вийти',
            onPressed: () => _confirmLogout(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // 1. Перманентне попередження при втраті мережі
          if (!network.isOnline)
            Container(
              width: double.infinity,
              color: Colors.red.shade700,
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              child: const Row(
                children: [
                  Icon(Icons.wifi_off, color: Colors.white, size: 18),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Офлайн-режим: немає інтернету. Дані можуть бути неактуальними.',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // 2. Картка потокових даних від MQTT-брокера
          Card(
            margin: const EdgeInsets.all(12),
            color: Colors.green.shade50,
            child: ListTile(
              leading: Icon(
                Icons.sensors,
                color: mqtt.isConnected ? Colors.green : Colors.grey,
                size: 32,
              ),
              title: const Text('MQTT (${MqttService.topic})'),
              subtitle: Text(mqtt.connectionStatusText),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    mqtt.latestTemperature,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (!mqtt.isConnected && network.isOnline)
                    IconButton(
                      icon: const Icon(Icons.refresh),
                      tooltip: 'Перепідключити MQTT',
                      onPressed: () => context.read<MqttService>().connect(),
                    ),
                ],
              ),
            ),
          ),

          // 3. Список локальних датчиків (CRUD)
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _sensors.isEmpty
                    ? const Center(
                        child: Text('Немає датчиків. Натисніть + щоб додати.'),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        itemCount: _sensors.length,
                        itemBuilder: (context, index) {
                          final sensor = _sensors[index];
                          return Card(
                            child: ListTile(
                              title: Text(
                                sensor.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Text(
                                'Зона: ${sensor.zone} • Вологість: ${sensor.moisturePercent}%',
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Switch(
                                    value: sensor.isPumpActive,
                                    onChanged: (_) => _togglePump(sensor),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.edit_outlined),
                                    onPressed: () => _showSensorDialog(
                                      existingSensor: sensor,
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      color: Colors.red,
                                    ),
                                    onPressed: () => _deleteSensor(sensor.id),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showSensorDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }
}