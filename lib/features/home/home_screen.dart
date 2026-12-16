// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/di/service_locator.dart';
import '../../core/services/mqtt_service.dart';
import '../../core/services/network_service.dart';
import '../../domain/models/user_model.dart';
import '../../domain/repositories/i_auth_repository.dart';
import '../../domain/repositories/i_sensor_repository.dart';
import '../auth/login_screen.dart';
import 'cubit/sensor_cubit.dart';
import 'profile_screen.dart';
import 'sensor_form_dialog.dart';
import 'widgets/flashlight_easter_egg.dart';
import 'widgets/sensor_list_view.dart';

class HomeScreen extends StatelessWidget {
  final UserModel user;

  const HomeScreen({super.key, required this.user});

  Future<void> _handleCreate(BuildContext context) async {
    final cubit = context.read<SensorCubit>();
    final created = await showSensorFormDialog(context);
    if (created != null) {
      await cubit.addSensor(created);
    }
  }

  Future<void> _confirmLogout(BuildContext context) async {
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
    if (ok == true && context.mounted) {
      context.read<MqttService>().disconnect();
      await sl<IAuthRepository>().logout();
      if (!context.mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => LoginScreen(
            authRepository: sl<IAuthRepository>(),
            sensorRepository: sl<ISensorRepository>(),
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

    return BlocProvider(
      create: (_) => sl<SensorCubit>()..loadSensors(),
      child: Builder(
        builder: (innerContext) => Scaffold(
          appBar: AppBar(
            title: GestureDetector(
              onLongPress: () => triggerFlashlightEasterEgg(innerContext),
              child: const Text('GreenPulse IoT'),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () => innerContext.read<SensorCubit>().loadSensors(),
              ),
              IconButton(
                icon: const Icon(Icons.person_outline),
                onPressed: () => Navigator.push(
                  innerContext,
                  MaterialPageRoute(
                    builder: (_) => ProfileScreen(
                      user: user,
                      authRepository: sl<IAuthRepository>(),
                      sensorRepository: sl<ISensorRepository>(),
                    ),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.logout),
                onPressed: () => _confirmLogout(innerContext),
              ),
            ],
          ),
          body: Column(
            children: [
              if (!network.isOnline)
                Container(
                  width: double.infinity,
                  color: Colors.red.shade700,
                  padding: const EdgeInsets.symmetric(
                    vertical: 8,
                    horizontal: 16,
                  ),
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
              const Expanded(child: SensorListView()),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _handleCreate(innerContext),
            child: const Icon(Icons.add),
          ),
        ),
      ),
    );
  }
}
