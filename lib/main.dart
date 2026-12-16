// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/di/service_locator.dart';
import 'core/services/mqtt_service.dart';
import 'core/services/network_service.dart';
import 'domain/repositories/i_auth_repository.dart';
import 'domain/repositories/i_sensor_repository.dart';
import 'features/auth/login_screen.dart';
import 'features/home/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  setupServiceLocator();

  final authRepository = sl<IAuthRepository>();
  final currentUser = await authRepository.getCurrentUser();

  final mqttService = sl<MqttService>();
  if (currentUser != null) {
    mqttService.connect();
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: sl<NetworkService>()),
        ChangeNotifierProvider.value(value: mqttService),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'GreenPulse IoT',
        theme: ThemeData(colorSchemeSeed: Colors.green, useMaterial3: true),
        home: currentUser != null
            ? HomeScreen(user: currentUser)
            : LoginScreen(
                authRepository: authRepository,
                sensorRepository: sl<ISensorRepository>(),
              ),
      ),
    ),
  );
}
