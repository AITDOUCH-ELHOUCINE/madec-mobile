import 'dart:io';

import 'package:flutter/foundation.dart';

/// Checks whether the device can reach the public internet (not just Wi‑Fi/mobile radio).
class NetworkInfo {
  Future<bool> get isConnected async {
    // No DNS lookup in a browser (dart:io): the radio check is enough there.
    if (kIsWeb) return true;
    try {
      final result = await InternetAddress.lookup('one.one.one.one')
          .timeout(const Duration(seconds: 4));
      return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }
}
