// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/services/mqtt_service.dart';
import 'core/services/network_service.dart';
import 'data/repositories/local_auth_repository.dart';
import 'domain/models/user_model.dart';
import 'domain/repositories/i_auth_repository.dart';
import 'domain/repositories/i_sensor_repository.dart';
import 'features/auth/login_screen.dart';
import 'features/home/home_screen.dart';
import 'core/services/api_client.dart';
import 'data/repositories/remote_sensor_repository.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final IAuthRepository authRepository = LocalAuthRepository();
  final ISensorRepository sensorRepository = RemoteSensorRepository(
    ApiClient(),
  );
  final UserModel? savedUser = await authRepository.getCurrentUser();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => NetworkService()),
        ChangeNotifierProvider(create: (_) => MqttService()..connect()),
      ],
      child: GreenPulseApp(
        authRepository: authRepository,
        sensorRepository: sensorRepository,
        initialUser: savedUser,
      ),
    ),
  );
}

class GreenPulseApp extends StatelessWidget {
  final IAuthRepository authRepository;
  final ISensorRepository sensorRepository;
  final UserModel? initialUser;

  const GreenPulseApp({
    super.key,
    required this.authRepository,
    required this.sensorRepository,
    required this.initialUser,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GreenPulse IoT',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: initialUser != null
          ? HomeScreen(
              user: initialUser!,
              authRepository: authRepository,
              sensorRepository: sensorRepository,
            )
          : LoginScreen(
              authRepository: authRepository,
              sensorRepository: sensorRepository,
            ),
    );
  }
}
