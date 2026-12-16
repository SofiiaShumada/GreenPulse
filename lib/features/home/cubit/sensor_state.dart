import 'package:equatable/equatable.dart';

import '../../../domain/models/sensor_model.dart';

abstract class SensorState extends Equatable {
  const SensorState();

  @override
  List<Object?> get props => [];
}

class SensorInitial extends SensorState {
  const SensorInitial();
}

class SensorLoading extends SensorState {
  const SensorLoading();
}

class SensorLoaded extends SensorState {
  final List<SensorModel> sensors;

  const SensorLoaded(this.sensors);

  @override
  List<Object?> get props => [sensors];
}

class SensorError extends SensorState {
  final String message;

  const SensorError(this.message);

  @override
  List<Object?> get props => [message];
}
