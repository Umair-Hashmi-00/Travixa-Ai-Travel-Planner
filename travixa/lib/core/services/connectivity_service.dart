import 'package:connectivity_plus/connectivity_plus.dart';

/// Exposes current & streaming connectivity state so repositories can
/// decide between hitting the network or falling back to Hive-cached data,
/// and so the UI can show an offline banner.
class ConnectivityService {
  final Connectivity _connectivity = Connectivity();

  Future<bool> get isConnected async {
    final result = await _connectivity.checkConnectivity();
    return !result.contains(ConnectivityResult.none);
  }

  Stream<bool> get onConnectivityChanged =>
      _connectivity.onConnectivityChanged.map((results) => !results.contains(ConnectivityResult.none));
}
