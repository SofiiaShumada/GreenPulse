import 'package:lab1_counter/widgets/custom_text_field.dart';
import 'package:lab1_counter/widgets/primary_button.dart';
import 'package:material_ui/material_ui.dart';

class RegistrationScreen extends StatelessWidget {
  const RegistrationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Реєстрація')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    'Новий акаунт оператора',
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text('Створіть профіль для моніторингу IoT-вузлів'),
                  const SizedBox(height: 24),
                  const CustomTextField(
                    label: "Ім'я та прізвище",
                    hint: 'Софія Шумада',
                    icon: Icons.person_outline,
                  ),
                  const SizedBox(height: 16),
                  const CustomTextField(
                    label: 'Електронна пошта',
                    hint: 'sofi@greenhouse.ua',
                    icon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 16),
                  const CustomTextField(
                    label: 'ID контролера теплиці',
                    hint: 'ESP32-GH-01',
                    icon: Icons.memory_outlined,
                  ),
                  const SizedBox(height: 16),
                  const CustomTextField(
                    label: 'Пароль',
                    icon: Icons.lock_outline,
                    obscureText: true,
                  ),
                  const SizedBox(height: 24),
                  PrimaryButton(
                    text: 'Створити акаунт',
                    icon: Icons.person_add_alt_1,
                    onPressed: () {
                      Navigator.pushReplacementNamed(context, '/dashboard');
                    },
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Вже є акаунт? Повернутися до входу'),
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
