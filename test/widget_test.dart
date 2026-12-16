import 'package:flutter_test/flutter_test.dart';
import 'package:lab1_counter/data/repositories/local_auth_repository.dart';
import 'package:lab1_counter/data/repositories/local_sensor_repository.dart';
import 'package:lab1_counter/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('SmartGreenhouse renders login screen initially', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    await tester.pumpWidget(
      GreenPulseApp(
        authRepository: LocalAuthRepository(),
        sensorRepository: LocalSensorRepository(),
        initialUser: null,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('SmartGreenhouse'), findsOneWidget);
    expect(find.text('Увійти'), findsOneWidget);
  });
}
