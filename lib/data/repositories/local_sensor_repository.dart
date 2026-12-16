import 'dart:convert';

import 'package:lab1_counter/domain/models/sensor_model.dart';
import 'package:lab1_counter/domain/repositories/i_sensor_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalSensorRepository implements ISensorRepository {
  static const String _sensorsStorageKey = 'greenhouse_sensors_list';

  @override
  Future<List<SensorModel>> getSensors() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? rawList = prefs.getString(_sensorsStorageKey);

    if (rawList == null) {
      final List<SensorModel> defaultSensors = <SensorModel>[
        const SensorModel(
          id: '1',
          name: 'ESP32-Soil-01',
          zone: 'Теплиця А (Томати)',
          moisturePercent: 64,
          isPumpActive: false,
        ),
        const SensorModel(
          id: '2',
          name: 'ESP32-Soil-02',
          zone: 'Теплиця Б (Огірки)',
          moisturePercent: 32,
          isPumpActive: true,
        ),
      ];
      await _saveAll(defaultSensors);
      return defaultSensors;
    }

    final List<dynamic> decodedList = jsonDecode(rawList) as List<dynamic>;
    return decodedList
        .map(
          (dynamic item) => SensorModel.fromJson(item as Map<String, dynamic>),
        )
        .toList();
  }

  @override
  Future<void> addSensor(SensorModel sensor) async {
    final List<SensorModel> current = await getSensors();
    current.add(sensor);
    await _saveAll(current);
  }

  @override
  Future<void> updateSensor(SensorModel updatedSensor) async {
    final List<SensorModel> current = await getSensors();
    final int index = current.indexWhere(
      (SensorModel item) => item.id == updatedSensor.id,
    );
    if (index != -1) {
      current[index] = updatedSensor;
      await _saveAll(current);
    }
  }

  @override
  Future<void> deleteSensor(String id) async {
    final List<SensorModel> current = await getSensors();
    current.removeWhere((SensorModel item) => item.id == id);
    await _saveAll(current);
  }

  Future<void> _saveAll(List<SensorModel> sensors) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String encoded = jsonEncode(
      sensors.map((SensorModel s) => s.toJson()).toList(),
    );
    await prefs.setString(_sensorsStorageKey, encoded);
  }
}
