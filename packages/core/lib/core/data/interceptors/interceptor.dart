import 'package:app_core/core/data/db/db_config_repository.dart';
import 'package:app_core/core/data/db/offline_handler.dart';
import 'package:app_core/core/device/config/device_configurations.dart';
import 'package:app_core/core/extensions/dio_request_extension.dart';
import 'package:app_core/core/utils/connectivity_handler.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

class RequestBypassInterceptor extends Interceptor {
  RequestBypassInterceptor(
      {OfflineHandler? offlineHandler,
      this.canHandleConnectionFailure = _isOfflineApi})
      : _handler = offlineHandler;

  final OfflineHandler? _handler;

  final bool Function(RequestOptions) canHandleConnectionFailure;

  static bool _isOfflineApi(RequestOptions options) => options.isOfflineApi;

  bool get _isOfflineSupported =>
      GetIt.instance.isRegistered<DbConfigRepository>() &&
      (_handler != null || GetIt.instance.isRegistered<OfflineHandler>());

  DbConfigRepository get _dbConfig => GetIt.instance<DbConfigRepository>();
  OfflineHandler get _offlineHandler =>
      _handler ?? GetIt.instance<OfflineHandler>();

  @override
  Future<void> onRequest(
      RequestOptions options, RequestInterceptorHandler handler) async {
    if (_isOfflineSupported &&
        !ConnectivityHandler().isConnected &&
        options.isOfflineApi &&
        DeviceConfiguration.isOfflineSupportedDevice &&
        _dbConfig.state.storeData &&
        !options.isFromQueueItem) {
      await _offlineHandler.handleRequest(options, handler);
    } else {
      super.onRequest(options, handler);
    }
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) async {
    if (_isOfflineSupported &&
        _dbConfig.state.storeInBothOfflineAndOnline &&
        response.requestOptions.isOfflineApi &&
        !response.requestOptions.isFromQueueItem) {
      response.requestOptions.notRequiredToStoreInQueue = true;
      await _offlineHandler.storeLocally(response.requestOptions);
    }
    super.onResponse(response, handler);
  }

  @override
  Future onError(DioException err, ErrorInterceptorHandler handler) async {
    if (_isOfflineSupported &&
        err.type == DioExceptionType.connectionError &&
        _dbConfig.state.storeData &&
        !err.requestOptions.isFromQueueItem &&
        canHandleConnectionFailure(err.requestOptions)) {
      await _offlineHandler.handleRequest(err.requestOptions, handler);
    } else {
      super.onError(err, handler);
    }
  }
}
