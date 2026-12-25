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

    // Checked on top of the normal certificate validation, never instead of it.
    // (badCertificateCallback only runs for certificates already rejected.)
    dio.httpClientAdapter = IOHttpClientAdapter(
      validateCertificate: (cert, host, port) =>
          cert != null && sha256.convert(cert.der).toString() == pin,
    );
  }
}
