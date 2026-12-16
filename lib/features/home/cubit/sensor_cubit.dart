import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/models/sensor_model.dart';
import '../../../domain/repositories/i_sensor_repository.dart';
import 'sensor_state.dart';

class SensorCubit extends Cubit<SensorState> {
  final ISensorRepository _repository;

  SensorCubit(this._repository) : super(const SensorInitial());

  Future<void> loadSensors() async {
    emit(const SensorLoading());
    try {
      final sensors = await _repository.getSensors();
      emit(SensorLoaded(sensors));
    } catch (e) {
      emit(SensorError(e.toString()));
    }
  }

  Future<void> addSensor(SensorModel sensor) async {
    try {
      await _repository.addSensor(sensor);
      await loadSensors();
    } catch (e) {
      emit(SensorError(e.toString()));
    }
  }

  Future<void> updateSensor(SensorModel sensor) async {
    try {
      await _repository.updateSensor(sensor);
      await loadSensors();
    } catch (e) {
      emit(SensorError(e.toString()));
    }
  }

  Future<void> togglePump(SensorModel sensor) async {
    await updateSensor(sensor.copyWith(isPumpActive: !sensor.isPumpActive));
  }

  Future<void> deleteSensor(String id) async {
    try {
      await _repository.deleteSensor(id);
      await loadSensors();
    } catch (e) {
      emit(SensorError(e.toString()));
    }
  }
}
