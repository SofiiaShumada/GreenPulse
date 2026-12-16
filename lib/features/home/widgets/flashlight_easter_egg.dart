// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:my_flashlight_plugin/my_flashlight_plugin.dart';

Future<void> triggerFlashlightEasterEgg(BuildContext context) async {
  try {
    final isOn = await MyFlashlightPlugin.toggle();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isOn
              ? '🔦 Секретний режим: ліхтарик увімкнено!'
              : '🔦 Ліхтарик вимкнено',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  } on FlashlightUnsupportedException catch (e) {
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ліхтарик недоступний'),
        content: Text(e.message),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Зрозуміло'),
          ),
        ],
      ),
    );
  }
}
