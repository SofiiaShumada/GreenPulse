// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/models/sensor_model.dart';
import '../cubit/sensor_cubit.dart';
import '../cubit/sensor_state.dart';
import '../sensor_form_dialog.dart';
import '../sensor_tile.dart';

class SensorListView extends StatelessWidget {
  const SensorListView({super.key});

  Future<void> _openEditDialog(BuildContext context, SensorModel sensor) async {
    final cubit = context.read<SensorCubit>();
    final updated = await showSensorFormDialog(context, existing: sensor);
    if (updated != null) {
      await cubit.updateSensor(updated);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SensorCubit, SensorState>(
      builder: (context, state) {
        if (state is SensorLoading || state is SensorInitial) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is SensorError) {
          return Center(child: Text('Помилка: ${state.message}'));
        }
        if (state is SensorLoaded) {
          if (state.sensors.isEmpty) {
            return const Center(child: Text('Список датчиків порожній'));
          }
          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: state.sensors.length,
            itemBuilder: (_, i) {
              final sensor = state.sensors[i];
              return SensorTile(
                sensor: sensor,
                onTogglePump: () =>
                    context.read<SensorCubit>().togglePump(sensor),
                onEdit: () => _openEditDialog(context, sensor),
                onDelete: () =>
                    context.read<SensorCubit>().deleteSensor(sensor.id),
              );
            },
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}
