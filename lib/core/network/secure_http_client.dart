import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart';
import 'package:my_madec/core/config/app_config.dart';

/// Optional certificate pinning for Dio.
///
/// Without a pin, the platform's normal TLS validation applies. With a pin, the
/// system trust store is ignored: only chains ending in a pinned certificate are
/// accepted, so a certificate from any other CA is rejected.
class SecureHttpClient {
  SecureHttpClient._();

  static void configure(Dio dio) {
    if (kIsWeb) return;

    final pinned = AppConfig.tlsPinnedCaBase64.trim();
    if (pinned.isEmpty) return;

    // An invalid value throws here: never fall back to unpinned TLS.
    final context = SecurityContext(withTrustedRoots: false)
      ..setTrustedCertificatesBytes(base64.decode(pinned));

    dio.httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: () => HttpClient(context: context),
    );
  }
}
