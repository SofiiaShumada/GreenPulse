// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../domain/models/sensor_model.dart';

Future<SensorModel?> showSensorFormDialog(
  BuildContext context, {
  SensorModel? existing,
}) {
  final nameCtrl = TextEditingController(text: existing?.name ?? '');
  final zoneCtrl = TextEditingController(text: existing?.zone ?? '');
  final moistureCtrl = TextEditingController(
    text: existing?.moisturePercent.toString() ?? '45',
  );
  final formKey = GlobalKey<FormState>();

  return showDialog<SensorModel>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(existing == null ? 'Новий датчик' : 'Редагувати датчик'),
      content: Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Назва датчика'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Введіть назву' : null,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: zoneCtrl,
              decoration: const InputDecoration(labelText: 'Зона теплиці'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Введіть зону' : null,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: moistureCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Вологість (%)'),
              validator: (v) {
                final val = int.tryParse(v ?? '');
                if (val == null || val < 0 || val > 100) {
                  return 'Від 0 до 100';
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Скасувати'),
        ),
        FilledButton(
          onPressed: () {
            if (!formKey.currentState!.validate()) return;
            final result = SensorModel(
              id:
                  existing?.id ??
                  DateTime.now().millisecondsSinceEpoch.toString(),
              name: nameCtrl.text.trim(),
              zone: zoneCtrl.text.trim(),
              moisturePercent: int.parse(moistureCtrl.text.trim()),
              isPumpActive: existing?.isPumpActive ?? false,
            );
            Navigator.pop(ctx, result);
          },
          child: const Text('Зберегти'),
        ),
      ],
    ),
  );
}
