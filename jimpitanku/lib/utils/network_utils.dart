import 'package:connectivity_plus/connectivity_plus.dart';
import 'dart:async';

enum ConnectionStatus {
  online,
  offline,
  unknown,
}

class NetworkUtils {
  static final Connectivity _connectivity = Connectivity();

  static Stream<ConnectionStatus> get onConnectivityChanged async* {
    yield* _connectivity.onConnectivityChanged.map((result) {
      switch (result) {
        case ConnectivityResult.wifi:
          return ConnectionStatus.online;
        case ConnectivityResult.mobile:
          return ConnectionStatus.online;
        case ConnectivityResult.ethernet:
          return ConnectionStatus.online;
        case ConnectivityResult.bluetooth:
          return ConnectionStatus.online;
        case ConnectivityResult.vpn:
          return ConnectionStatus.online;
        case ConnectivityResult.other:
          return ConnectionStatus.online;
        case ConnectivityResult.none:
          return ConnectionStatus.offline;
        default:
          return ConnectionStatus.unknown;
      }
    });
  }

  static Future<ConnectionStatus> checkConnectionStatus() async {
    final result = await _connectivity.checkConnectivity();
    switch (result) {
      case ConnectivityResult.wifi:
        return ConnectionStatus.online;
      case ConnectivityResult.mobile:
        return ConnectionStatus.online;
      case ConnectivityResult.ethernet:
        return ConnectionStatus.online;
      case ConnectivityResult.bluetooth:
        return ConnectionStatus.online;
      case ConnectivityResult.vpn:
        return ConnectionStatus.online;
      case ConnectivityResult.other:
        return ConnectionStatus.online;
      case ConnectivityResult.none:
        return ConnectionStatus.offline;
      default:
        return ConnectionStatus.unknown;
    }
  }

  static bool isOnline(ConnectionStatus status) {
    return status == ConnectionStatus.online;
  }

  static bool isOffline(ConnectionStatus status) {
    return status == ConnectionStatus.offline;
  }
}
