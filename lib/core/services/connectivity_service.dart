import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:my_madec/core/network/network_info.dart';

/// MOB-18 — Detects loss of network connectivity (radio + internet reachability).
class ConnectivityService {
  ConnectivityService() {
    _ready = _init();
  }

  final NetworkInfo _networkInfo = NetworkInfo();
  final ValueNotifier<bool> isOnline = ValueNotifier(true);

  late final Future<void> _ready;
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  Timer? _offlinePollTimer;

  Future<void> get ready => _ready;

  Future<void> _init() async {
    _subscription = Connectivity().onConnectivityChanged.listen((_) => refresh());
    await refresh();
  }

  Future<void> refresh() async {
    final results = await Connectivity().checkConnectivity();
    final hasInterface = results.any((r) => r != ConnectivityResult.none);

    if (!hasInterface) {
      _setOnline(false);
      return;
    }

    final hasInternet = await _networkInfo.isConnected;
    _setOnline(hasInternet);
  }

  void _setOnline(bool online) {
    isOnline.value = online;
    if (online) {
      _offlinePollTimer?.cancel();
      _offlinePollTimer = null;
    } else {
      _offlinePollTimer ??= Timer.periodic(
        const Duration(seconds: 3),
        (_) => refresh(),
      );
    }
  }

  void dispose() {
    _offlinePollTimer?.cancel();
    _subscription?.cancel();
    isOnline.dispose();
  }
}
