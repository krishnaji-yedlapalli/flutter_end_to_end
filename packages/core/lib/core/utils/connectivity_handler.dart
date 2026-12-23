import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityHandler {
  static final _singleton = ConnectivityHandler._internal();

  StreamSubscription<List<ConnectivityResult>>? _subscription;

  StreamController<bool> connectionChangeStatusController =
      StreamController<bool>.broadcast();

  final Connectivity _connectivity = Connectivity();

  ConnectivityHandler._internal();

  bool _isConnected = false;
  bool _isInitialized = false;

  bool get isConnected => _isConnected;
  bool get isInitialized => _isInitialized;

  factory ConnectivityHandler() {
    return _singleton;
  }

  dispose() {
    _subscription?.cancel();
    connectionChangeStatusController.close();
  }

  void initialize() async {
    assert(_subscription == null, 'Already connectivity handler initialized');

    if ((await _connectivity.checkConnectivity()).firstOrNull !=
        ConnectivityResult.none) {
      _isConnected = true;
    }
    _isInitialized = true;
    _connectivityListener();
  }

  void _connectivityListener() {
    _subscription = _connectivity.onConnectivityChanged
        .listen((List<ConnectivityResult> result) {
      late bool currentState;
      if (result.firstOrNull == ConnectivityResult.none) {
        currentState = false;
      } else {
        currentState = true;
      }

      if (currentState != _isConnected) {
        _isConnected = currentState;
        connectionChangeStatusController.add(_isConnected);
      }
    });
  }
}
