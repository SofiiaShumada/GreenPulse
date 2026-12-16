import 'package:lab1_counter/domain/models/sensor_model.dart';

abstract class ISensorRepository {
  Future<List<SensorModel>> getSensors();
  Future<void> addSensor(SensorModel sensor);
  Future<void> updateSensor(SensorModel updatedSensor);
  Future<void> deleteSensor(String id);
}
