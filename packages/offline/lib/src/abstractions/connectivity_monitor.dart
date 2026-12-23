abstract class ConnectivityMonitor {
  bool get isConnected;
  Stream<bool> get onChanged;
}
