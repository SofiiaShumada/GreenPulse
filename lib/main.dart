import 'package:lab1_counter/screens/dashboard_screen.dart';
import 'package:lab1_counter/screens/login_screen.dart';
import 'package:lab1_counter/screens/registration_screen.dart';
import 'package:lab1_counter/screens/user_profile_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const SmartGreenhouseApp());
}

class SmartGreenhouseApp extends StatelessWidget {
  const SmartGreenhouseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SmartGreenhouse',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      initialRoute: '/login',
      routes: <String, WidgetBuilder>{
        '/login': (BuildContext context) => const LoginScreen(),
        '/register': (BuildContext context) => const RegistrationScreen(),
        '/dashboard': (BuildContext context) => const DashboardScreen(),
        '/profile': (BuildContext context) => const UserProfileScreen(),
      },
    );
  }
}
