import 'package:lab1_counter/domain/models/sensor_model.dart';
import 'package:lab1_counter/domain/models/user_model.dart';
import 'package:lab1_counter/domain/repositories/i_auth_repository.dart';
import 'package:lab1_counter/domain/repositories/i_sensor_repository.dart';
import 'package:lab1_counter/features/home/profile_screen.dart';
import 'package:material_ui/material_ui.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    required this.currentUser,
    required this.authRepository,
    required this.sensorRepository,
    super.key,
  });

  final UserModel currentUser;
  final IAuthRepository authRepository;
  final ISensorRepository sensorRepository;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<SensorModel> _sensors = <SensorModel>[];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSensors();
  }

  // READ
  Future<void> _loadSensors() async {
    setState(() {
      _isLoading = true;
    });
    final List<SensorModel> loaded = await widget.sensorRepository.getSensors();
    if (!mounted) {
      return;
    }
    setState(() {
      _sensors = loaded;
      _isLoading = false;
    });
  }

  // CREATE & UPDATE Dialog
  Future<void> _showSensorDialog({SensorModel? existingSensor}) async {
    final TextEditingController nameController = TextEditingController(
      text: existingSensor?.name ?? '',
    );
    final TextEditingController zoneController = TextEditingController(
      text: existingSensor?.zone ?? '',
    );
    final TextEditingController moistureController = TextEditingController(
      text: existingSensor?.moisturePercent.toString() ?? '50',
    );
    final GlobalKey<FormState> dialogFormKey = GlobalKey<FormState>();

    final bool? isSaved = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(
            existingSensor == null ? 'Новий IoT-датчик' : 'Редагувати датчик',
          ),
          content: Form(
            key: dialogFormKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Назва (напр. ESP32-03)',
                    ),
                    validator: (String? v) =>
                        (v == null || v.trim().isEmpty) ? 'Вкажіть назву' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: zoneController,
                    decoration: const InputDecoration(
                      labelText: 'Зона (напр. Теплиця В)',
                    ),
                    validator: (String? v) =>
                        (v == null || v.trim().isEmpty) ? 'Вкажіть зону' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: moistureController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Вологість ґрунту (0–100%)',
                    ),
                    validator: (String? v) {
                      final int? parsed = int.tryParse(v?.trim() ?? '');
                      if (parsed == null || parsed < 0 || parsed > 100) {
                        return 'Введіть число від 0 до 100';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Скасувати'),
            ),
            FilledButton(
              onPressed: () {
                if (dialogFormKey.currentState?.validate() ?? false) {
                  Navigator.of(dialogContext).pop(true);
                }
              },
              child: const Text('Зберегти'),
            ),
          ],
        );
      },
    );

    if (isSaved != true) {
      return;
    }

    final int moisture = int.parse(moistureController.text.trim());

    if (existingSensor == null) {
      final SensorModel created = SensorModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: nameController.text.trim(),
        zone: zoneController.text.trim(),
        moisturePercent: moisture,
        isPumpActive: moisture < 40,
      );
      await widget.sensorRepository.addSensor(created);
    } else {
      final SensorModel updated = existingSensor.copyWith(
        name: nameController.text.trim(),
        zone: zoneController.text.trim(),
        moisturePercent: moisture,
      );
      await widget.sensorRepository.updateSensor(updated);
    }

    await _loadSensors();
  }

  // UPDATE (Перемикач поливу)
  Future<void> _togglePump(SensorModel sensor) async {
    final SensorModel updated = sensor.copyWith(
      isPumpActive: !sensor.isPumpActive,
    );
    await widget.sensorRepository.updateSensor(updated);
    await _loadSensors();
  }

  // DELETE
  Future<void> _deleteSensor(String id) async {
    await widget.sensorRepository.deleteSensor(id);
    await _loadSensors();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text('SmartGreenhouse'),
            Text(
              'Вітаємо, ${widget.currentUser.name}',
              style: theme.textTheme.labelMedium,
            ),
          ],
        ),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.account_circle_outlined),
            tooltip: 'Профіль',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ProfileScreen(
                    user: widget.currentUser,
                    authRepository: widget.authRepository,
                    sensorRepository: widget.sensorRepository,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _sensors.isEmpty
              ? const Center(
                  child: Text('Немає підключених датчиків. Натисніть +'),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16.0),
                  itemCount: _sensors.length,
                  itemBuilder: (BuildContext context, int index) {
                    final SensorModel sensor = _sensors[index];
                    final bool isDry = sensor.moisturePercent < 40;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12.0),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Icon(
                                  Icons.sensors,
                                  color: isDry ? Colors.orange : Colors.green,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    sensor.name,
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.edit_outlined),
                                  tooltip: 'Редагувати',
                                  onPressed: () => _showSensorDialog(
                                    existingSensor: sensor,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline),
                                  color: Colors.red.shade600,
                                  tooltip: 'Видалити',
                                  onPressed: () => _deleteSensor(sensor.id),
                                ),
                              ],
                            ),
                            Text(
                              sensor.zone,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: <Widget>[
                                Text(
                                  'Вологість: ${sensor.moisturePercent}%',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    color: isDry
                                        ? Colors.orange.shade800
                                        : Colors.green.shade800,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Row(
                                  children: <Widget>[
                                    const Text('Полив: '),
                                    Switch(
                                      value: sensor.isPumpActive,
                                      onChanged: (_) => _togglePump(sensor),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showSensorDialog(),
        icon: const Icon(Icons.add),
        label: const Text('Додати датчик'),
      ),
    );
  }
}