import 'package:lab1_counter/domain/models/user_model.dart';
import 'package:lab1_counter/domain/repositories/i_auth_repository.dart';
import 'package:lab1_counter/domain/repositories/i_sensor_repository.dart';
import 'package:lab1_counter/features/auth/login_screen.dart';
import 'package:material_ui/material_ui.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    required this.user,
    required this.authRepository,
    required this.sensorRepository,
    super.key,
  });

  final UserModel user;
  final IAuthRepository authRepository;
  final ISensorRepository sensorRepository;

  Future<void> _handleLogout(BuildContext context) async {
    await authRepository.logout();
    if (!context.mounted) {
      return;
    }
    await Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => LoginScreen(
          authRepository: authRepository,
          sensorRepository: sensorRepository,
        ),
      ),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Профіль агронома')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            CircleAvatar(
              radius: 44,
              backgroundColor: theme.colorScheme.primaryContainer,
              child: Icon(
                Icons.person,
                size: 48,
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      "Ім'я користувача",
                      style: theme.textTheme.labelMedium,
                    ),
                    Text(user.name, style: theme.textTheme.titleLarge),
                    const Divider(height: 24),
                    Text(
                      'Електронна пошта',
                      style: theme.textTheme.labelMedium,
                    ),
                    Text(user.email, style: theme.textTheme.titleMedium),
                  ],
                ),
              ),
            ),
            const Spacer(),
            OutlinedButton.icon(
              onPressed: () => _handleLogout(context),
              icon: const Icon(Icons.logout),
              label: const Padding(
                padding: EdgeInsets.symmetric(vertical: 12.0),
                child: Text('Вийти з акаунту'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
