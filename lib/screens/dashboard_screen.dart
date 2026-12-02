import 'package:lab1_counter/widgets/primary_button.dart';
import 'package:lab1_counter/widgets/sensor_metric_card.dart';
import 'package:material_ui/material_ui.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Widget> sensorCards = <Widget>[
      const SensorMetricCard(
        title: 'Температура',
        value: '24.5',
        unit: '°C',
        status: 'Норма (20–26°C)',
        icon: Icons.thermostat_rounded,
        accentColor: Colors.orange,
      ),
      const SensorMetricCard(
        title: 'Вологість ґрунту',
        value: '68',
        unit: '%',
        status: 'Оптимально',
        icon: Icons.water_drop_rounded,
        accentColor: Colors.blue,
      ),
      const SensorMetricCard(
        title: 'Освітленість',
        value: '840',
        unit: 'lx',
        status: 'Фітолампи активні',
        icon: Icons.wb_sunny_rounded,
        accentColor: Colors.amber,
      ),
      const SensorMetricCard(
        title: 'Рівень CO₂',
        value: '420',
        unit: 'ppm',
        status: 'Вентиляція: Авто',
        icon: Icons.air_rounded,
        accentColor: Colors.teal,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Теплиця №1 • ESP32'),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.account_circle_outlined),
            tooltip: 'Профіль користувача',
            onPressed: () => Navigator.pushNamed(context, '/profile'),
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final int crossAxisCount = constraints.maxWidth > 650 ? 4 : 2;
            final double aspectRatio = constraints.maxWidth > 650 ? 1.05 : 1.15;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Card(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    child: const ListTile(
                      leading: Icon(Icons.wifi_tethering, color: Colors.green),
                      title: Text('Контролер ESP32-S3: Онлайн'),
                      subtitle: Text('Останнє оновлення: щойно (MQTT)'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  GridView.count(
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: aspectRatio,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: sensorCards,
                  ),
                  const SizedBox(height: 20),
                  PrimaryButton(
                    text: 'Запустити крапельний полив (5 хв)',
                    icon: Icons.shower_outlined,
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Команду поливу надіслано на реле №1'),
                        ),
                      );
                    },
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
