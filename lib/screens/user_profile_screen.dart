import 'package:lab1_counter/widgets/primary_button.dart';
import 'package:material_ui/material_ui.dart';

class UserProfileScreen extends StatelessWidget {
  const UserProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Профіль користувача')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                children: <Widget>[
                  CircleAvatar(
                    radius: 48,
                    backgroundColor: theme.colorScheme.primaryContainer,
                    child: Icon(
                      Icons.person,
                      size: 48,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Софія Шумада',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text('Головний агроном • Група КБ-308'),
                  const SizedBox(height: 24),
                  const Card(
                    child: Column(
                      children: <Widget>[
                        ListTile(
                          leading: Icon(Icons.email_outlined),
                          title: Text('Електронна пошта'),
                          subtitle: Text('sofiia.shumada@greenhouse.ua'),
                        ),
                        Divider(height: 1),
                        ListTile(
                          leading: Icon(Icons.developer_board),
                          title: Text('Прив’язаний контролер'),
                          subtitle: Text('ESP32-GH-01 (Прошивка v2.4.1)'),
                        ),
                        Divider(height: 1),
                        ListTile(
                          leading: Icon(Icons.notifications_active_outlined),
                          title: Text('Сповіщення про критичну вологість'),
                          subtitle: Text('Увімкнено (< 45%)'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  PrimaryButton(
                    text: 'Вийти з акаунту',
                    icon: Icons.logout,
                    onPressed: () {
                      Navigator.pushNamedAndRemoveUntil(
                        context,
                        '/login',
                        (Route<dynamic> route) => false,
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
