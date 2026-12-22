import 'package:app_core/core/data/network/network_client.dart';
import 'package:get_it/get_it.dart';
import 'package:mqtt_client/mqtt_server_client.dart';
import 'package:smart_control_mqtt/core/smart_control_mqtt_network_module.dart';

import '../features/domain/cubit/smart_control_dashboard_cubit.dart';
import '../features/smart_device_control/data/respository/smart_device_control_repo_impl.dart';
import '../features/smart_device_control/domain/repository/smart_device_control_repo.dart';
import '../features/smart_device_control/domain/use_cases/device_status_useCase.dart';
import '../features/smart_device_control/domain/use_cases/smart_device_ctrl_useCase.dart';
import '../features/smart_device_control/presentation/cubit/smart_device_mqtt_control_cubit.dart';
import '../shared/models/smart_control_model.dart';

class SmartControlMqttInjectionModule {
  SmartControlMqttInjectionModule._(); // Private constructor to enforce singleton

  static final SmartControlMqttInjectionModule _instance =
      SmartControlMqttInjectionModule._();

  factory SmartControlMqttInjectionModule() => _instance;

  final GetIt injector = GetIt.instance;

  void registerDependencies() {
    _registerApiDependencies();
    _registerRepositories();
    _registerUseCases();
    _registerBlocs();
  }

  void _registerApiDependencies() {
    injector.registerFactory<NetworkClient>(() => SmartControlMqttNetworkModule.build());
  }

  void _registerRepositories() {
    injector.registerFactory<SmartDeviceControlRepository>(
        () => SmartDeviceControlRepositoryImpl(injector()));
  }

  void _registerUseCases() {
    injector
      ..registerFactory<SmartDeviceStatusUseCase>(
          () => SmartDeviceStatusUseCase(injector()))
      ..registerFactory<SmartDeviceControlUseCase>(
          () => SmartDeviceControlUseCase(injector()));
  }

  void _registerBlocs() {
    injector.registerFactoryParam<SmartControlMqttDashboardCubit,
            MqttServerClient, void>(
        (mqttServerClient, _) =>
            SmartControlMqttDashboardCubit(mqttServerClient));
    injector.registerFactoryParam<SmartDeviceMqttControlCubit,
            SmartControlMqttModel, MqttServerClient>(
        (smartControl, mqtt) =>
            SmartDeviceMqttControlCubit(smartControl, mqtt));
  }

  void unRegisterDependencies() {
    // Unregister Blocs
    injector
      ..unregister<SmartControlMqttDashboardCubit>()
      ..unregister<SmartDeviceMqttControlCubit>();

    // Unregister Use Cases
    injector
      ..unregister<SmartDeviceStatusUseCase>()
      ..unregister<SmartDeviceControlUseCase>();

    // Unregister Repositories
    injector.unregister<SmartDeviceControlRepository>();

    // Unregister Services
    injector.unregister<NetworkClient>();
  }
}
