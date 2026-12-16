import 'package:flutter_test/flutter_test.dart';
import 'package:lab1_counter/core/services/mqtt_service.dart';
import 'package:lab1_counter/core/services/network_service.dart';
import 'package:lab1_counter/data/repositories/local_auth_repository.dart';
import 'package:lab1_counter/data/repositories/local_sensor_repository.dart';
import 'package:lab1_counter/main.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('GreenPulse renders login screen initially', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => NetworkService()),
          ChangeNotifierProvider(create: (_) => MqttService()),
        ],
        child: GreenPulseApp(
          authRepository: LocalAuthRepository(),
          sensorRepository: LocalSensorRepository(),
          initialUser: null,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Увійти'), findsOneWidget);
  });
}
