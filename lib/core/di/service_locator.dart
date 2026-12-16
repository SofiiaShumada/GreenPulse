import 'package:get_it/get_it.dart';

import '../../data/repositories/local_auth_repository.dart';
import '../../data/repositories/remote_sensor_repository.dart';
import '../../domain/repositories/i_auth_repository.dart';
import '../../domain/repositories/i_sensor_repository.dart';
import '../../features/home/cubit/sensor_cubit.dart';
import '../services/api_client.dart';
import '../services/mqtt_service.dart';
import '../services/network_service.dart';

final GetIt sl = GetIt.instance;

void setupServiceLocator() {
  if (sl.isRegistered<ApiClient>()) return;

  sl.registerLazySingleton<ApiClient>(() => ApiClient());
  sl.registerLazySingleton<NetworkService>(() => NetworkService());
  sl.registerLazySingleton<MqttService>(() => MqttService());

  sl.registerLazySingleton<IAuthRepository>(() => LocalAuthRepository());
  sl.registerLazySingleton<ISensorRepository>(
    () => RemoteSensorRepository(sl<ApiClient>()),
  );

  sl.registerFactory<SensorCubit>(() => SensorCubit(sl<ISensorRepository>()));
}
