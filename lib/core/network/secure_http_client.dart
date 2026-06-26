import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart';
import 'package:my_madec/core/config/app_config.dart';

/// TLS validation + optional certificate pinning for Dio.
class SecureHttpClient {
  SecureHttpClient._();

  static void configure(Dio dio) {
    if (kIsWeb) return;

    // Only customize TLS when HTTPS + certificate pinning is configured.
    final pin = AppConfig.tlsPinSha256.trim().toLowerCase();
    if (!AppConfig.serverBaseUrl.startsWith('https://') || pin.isEmpty) {
      return;
    }

    dio.httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: () {
        final client = HttpClient();
        client.badCertificateCallback = (cert, host, port) {
          final fingerprint = sha256.convert(cert.der).toString();
          return fingerprint == pin;
        };
        return client;
      },
    );
  }
}
