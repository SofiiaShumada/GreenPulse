import 'package:lab1_counter/data/repositories/local_auth_repository.dart';
import 'package:lab1_counter/data/repositories/local_sensor_repository.dart';
import 'package:lab1_counter/domain/models/user_model.dart';
import 'package:lab1_counter/domain/repositories/i_auth_repository.dart';
import 'package:lab1_counter/domain/repositories/i_sensor_repository.dart';
import 'package:lab1_counter/features/auth/login_screen.dart';
import 'package:lab1_counter/features/home/home_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final IAuthRepository authRepository = LocalAuthRepository();
  final ISensorRepository sensorRepository = LocalSensorRepository();

  runApp(
    SmartGreenhouseApp(
      authRepository: authRepository,
      sensorRepository: sensorRepository,
    ),
  );
}

class SmartGreenhouseApp extends StatelessWidget {
  const SmartGreenhouseApp({
    required this.authRepository,
    required this.sensorRepository,
    super.key,
  });

  final IAuthRepository authRepository;
  final ISensorRepository sensorRepository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SmartGreenhouse',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: FutureBuilder<UserModel?>(
        future: authRepository.getCurrentUser(),
        builder: (BuildContext context, AsyncSnapshot<UserModel?> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          final UserModel? loggedInUser = snapshot.data;
          if (loggedInUser != null) {
            return HomeScreen(
              currentUser: loggedInUser,
              authRepository: authRepository,
              sensorRepository: sensorRepository,
            );
          }

          return LoginScreen(
            authRepository: authRepository,
            sensorRepository: sensorRepository,
          );
        },
      ),
    );
  }
}