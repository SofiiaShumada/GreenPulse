import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const InteractiveCounterApp());
}

class InteractiveCounterApp extends StatelessWidget {
  const InteractiveCounterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Лабораторна робота №1',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const CounterScreen(),
    );
  }
}

class CounterScreen extends StatefulWidget {
  const CounterScreen({super.key});

  @override
  State<CounterScreen> createState() => _CounterScreenState();
}

class _CounterScreenState extends State<CounterScreen> {
  static const String _resetCommand = 'Avada Kedavra';

  final TextEditingController _inputController = TextEditingController();
  int _counter = 0;
  String? _errorText;

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _processInput() {
    final String rawInput = _inputController.text.trim();

    if (rawInput.isEmpty) {
      _showValidationError('Поле введення не може бути порожнім.');
      return;
    }

    // Сценарій 2: Термінальна команда обнулення
    if (rawInput == _resetCommand) {
      setState(() {
        _counter = 0;
        _errorText = null;
      });
      _inputController.clear();
      _showFeedbackSnackBar(
        'Закляття спрацювало! Лічильник обнулено до 0.',
        Colors.deepPurple,
      );
      return;
    }

    // Сценарій 1: Перевірка та парсинг цілого числа (включно з від'ємними)
    final int? parsedNumber = int.tryParse(rawInput);
    if (parsedNumber != null) {
      setState(() {
        _counter += parsedNumber;
        _errorText = null;
      });
      _inputController.clear();
      return;
    }

    // Сценарій 3: Обробка невалідних даних (текст, дроби, спецсимволи)
    _showValidationError(
      'Некоректне значення. Введіть ціле число або "$_resetCommand".',
    );
  }

  void _showValidationError(String message) {
    setState(() {
      _errorText = message;
    });
    _showFeedbackSnackBar(message, Colors.red.shade700);
  }

  void _showFeedbackSnackBar(String message, Color backgroundColor) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: backgroundColor,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Реактивний лічильник'),
        centerTitle: true,
        backgroundColor: theme.colorScheme.inversePrimary,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 32.0,
                      horizontal: 16.0,
                    ),
                    child: Column(
                      children: <Widget>[
                        Text(
                          'Поточне значення лічильника:',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '$_counter',
                          style: theme.textTheme.displayLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                TextField(
                  controller: _inputController,
                  decoration: InputDecoration(
                    labelText: 'Введіть число або команду',
                    hintText: 'Наприклад: 5, -3 або Avada Kedavra',
                    errorText: _errorText,
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.edit_note),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.clear),
                      tooltip: 'Очистити поле',
                      onPressed: () {
                        _inputController.clear();
                        if (_errorText != null) {
                          setState(() {
                            _errorText = null;
                          });
                        }
                      },
                    ),
                  ),
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _processInput(),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: _processInput,
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14.0),
                    child: Text('Застосувати', style: TextStyle(fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
