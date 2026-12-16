// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../domain/models/sensor_model.dart';

class SensorTile extends StatelessWidget {
  final SensorModel sensor;
  final VoidCallback onTogglePump;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const SensorTile({
    super.key,
    required this.sensor,
    required this.onTogglePump,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(
          sensor.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          'Зона: ${sensor.zone} • Вологість: ${sensor.moisturePercent}%',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Switch(
              value: sensor.isPumpActive,
              onChanged: (_) => onTogglePump(),
            ),
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: onEdit,
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
