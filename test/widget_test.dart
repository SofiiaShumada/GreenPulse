import 'package:flutter_test/flutter_test.dart';
import 'package:lab1_counter/main.dart';

void main() {
  testWidgets('SmartGreenhouse navigation smoke test', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SmartGreenhouseApp());

    expect(find.text('SmartGreenhouse'), findsOneWidget);

    await tester.tap(find.text('Немає акаунту? Зареєструватися'));
    await tester.pumpAndSettle();
    expect(find.text('Новий акаунт оператора'), findsOneWidget);

    await tester.tap(find.text('Створити акаунт'));
    await tester.pumpAndSettle();
    expect(find.text('Теплиця №1 • ESP32'), findsOneWidget);
    expect(find.text('Температура'), findsOneWidget);
  });
}
