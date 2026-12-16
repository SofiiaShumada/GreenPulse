// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lab1_counter/core/di/service_locator.dart';
import 'package:lab1_counter/core/services/mqtt_service.dart';
import 'package:lab1_counter/core/services/network_service.dart';
import 'package:lab1_counter/domain/models/sensor_model.dart';
import 'package:lab1_counter/domain/models/user_model.dart';
import 'package:lab1_counter/domain/repositories/i_sensor_repository.dart';
import 'package:lab1_counter/features/home/home_screen.dart';

class _FakeSensorRepository implements ISensorRepository {
  final List<SensorModel> _items = [
    const SensorModel(
      id: '1',
      name: 'Температура теплиці',
      zone: 'Суктор А',
      moisturePercent: 65,
      isPumpActive: false,
    ),
  ];

  @override
  Future<List<SensorModel>> getSensors() async => List.of(_items);

  @override
  Future<void> addSensor(SensorModel sensor) async => _items.add(sensor);

  @override
  Future<void> updateSensor(SensorModel sensor) async {
    final idx = _items.indexWhere((s) => s.id == sensor.id);
    if (idx != -1) _items[idx] = sensor;
  }

  @override
  Future<void> deleteSensor(String id) async {
    _items.removeWhere((s) => s.id == id);
  }
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await sl.reset();
    setupServiceLocator();
    sl.unregister<ISensorRepository>();
    sl.registerLazySingleton<ISensorRepository>(() => _FakeSensorRepository());
  });

  testWidgets('HomeScreen renders title, sensor from Cubit and FAB', (
    WidgetTester tester,
  ) async {
    final testUser = UserModel(
      name: 'Sofiia',
      email: 'sofiia@example.com',
      password: 'password123',
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: sl<NetworkService>()),
          ChangeNotifierProvider.value(value: sl<MqttService>()),
        ],
        child: MaterialApp(home: HomeScreen(user: testUser)),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('GreenPulse IoT'), findsOneWidget);
    expect(find.text('Температура теплиці'), findsOneWidget);
    expect(find.byIcon(Icons.add), findsOneWidget);
  });
}
