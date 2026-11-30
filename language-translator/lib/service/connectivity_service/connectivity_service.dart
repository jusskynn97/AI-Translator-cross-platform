import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:injectable/injectable.dart';

/// Single source of truth for the device's online/offline status. This is
/// the only place in the app allowed to talk to `internet_connection_checker`
/// directly — everything else (services, repositories, view models) goes
/// through this instead.
///
/// Unlike `connectivity_plus` (which only reports whether a network
/// interface is attached), this actually verifies real internet reachability
/// by pinging a set of addresses, so e.g. being connected to Wi-Fi with no
/// internet access is correctly reported as offline.
@lazySingleton
class ConnectivityService {
  final InternetConnectionChecker _checker = .instance;

  /// One-off check of the current online status.
  Future<bool> get isOnline => _checker.hasConnection;

  /// Emits `true`/`false` whenever the device's internet reachability
  /// changes. Broadcast stream — safe for multiple listeners to subscribe
  /// independently (e.g. the offline badge, auto-retry logic, etc.).
  Stream<bool> get onStatusChanged =>
      _checker.onStatusChange.map((status) => status == .connected);
}
