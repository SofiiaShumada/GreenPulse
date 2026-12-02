import 'package:flutter_test/flutter_test.dart';
import 'package:lab1_counter/main.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'Counter increments, resets on command, and rejects invalid input',
    (WidgetTester tester) async {
      await tester.pumpWidget(const InteractiveCounterApp());

      expect(find.text('0'), findsOneWidget);

      // Сценарій 1: інкремент на 10
      await tester.enterText(find.byType(TextField), '10');
      await tester.tap(find.byType(FilledButton));
      await tester.pump();
      expect(find.text('10'), findsOneWidget);

      // Сценарій 3: невалідне введення (дріб)
      await tester.enterText(find.byType(TextField), '3.14');
      await tester.tap(find.byType(FilledButton));
      await tester.pump();
      expect(find.text('10'), findsOneWidget);

      // Сценарій 2: термінальна команда обнулення
      await tester.enterText(find.byType(TextField), 'Avada Kedavra');
      await tester.tap(find.byType(FilledButton));
      await tester.pump();
      expect(find.text('0'), findsOneWidget);
    },
  );
}
