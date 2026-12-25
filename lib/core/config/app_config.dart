import 'package:flutter/foundation.dart';

/// Runtime configuration via `--dart-define` (see `scripts/build_release_secure.sh`).
class AppConfig {
  AppConfig._();

  static const String _defaultServer = 'https://mymadec.madec.ma:10843';
  static const String _defaultMedia = 'https://mymadec.madec.ma:10843';

  static const String serverBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: _defaultServer,
  );

  static const String mediaBaseUrl = String.fromEnvironment(
    'MEDIA_BASE_URL',
    defaultValue: _defaultMedia,
  );

  static String get apiBaseUrl => '$serverBaseUrl/api/v1';

  /// Custom scheme for password-reset emails (opens the app, not admin web).
  /// Backend email CTA should use: `mymadec://reset-password?token={token}`
  static const String deepLinkScheme = 'mymadec';

  static String resetPasswordDeepLink(String token) =>
      '$deepLinkScheme://reset-password?token=${Uri.encodeComponent(token)}';

  /// SHA-256 fingerprint of the server certificate (hex, optional pinning).
  static const String tlsPinSha256 = String.fromEnvironment(
    'TLS_PIN_SHA256',
    defaultValue: '',
  );

  /// Release builds reject HTTP unless explicitly allowed (transitional dev server).
  static const bool allowInsecureHttp = bool.fromEnvironment(
    'ALLOW_INSECURE_HTTP',
    defaultValue: !kReleaseMode,
  );

  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  static const double fixedTaxRate = 0.10;
  static const Duration orderStatusPollInterval = Duration(seconds: 30);
  // Data is also refreshed when the app comes back to the foreground and on
  // push messages, so the background refresh can stay light.
  static const Duration dataSyncInterval = Duration(minutes: 3);

  static const String playStoreUrl = String.fromEnvironment(
    'PLAY_STORE_URL',
    defaultValue:
        'https://play.google.com/store/apps/details?id=com.mymadec.mobile',
  );

  static const String appStoreUrl = String.fromEnvironment(
    'APP_STORE_URL',
    defaultValue: '',
  );

  static void assertSecureForRelease() {
    if (!kReleaseMode) return;
    final insecure = serverBaseUrl.startsWith('http://') ||
        mediaBaseUrl.startsWith('http://');
    if (insecure && !allowInsecureHttp) {
      throw StateError(
        'Release build requires HTTPS. Pass '
        '--dart-define=API_BASE_URL=https://... or temporarily '
        '--dart-define=ALLOW_INSECURE_HTTP=true',
      );
    }
  }

  static String normalizeUploadPath(String path) {
    var normalized = path.trim().replaceAll('\\', '/');
    if (normalized.startsWith('/app/uploads/')) {
      normalized = normalized.substring('/app'.length);
    }
    if (normalized.startsWith('uploads/')) {
      normalized = '/$normalized';
    }
    if (normalized.startsWith('products/')) {
      normalized = '/uploads/$normalized';
    }
    if (!normalized.startsWith('/')) {
      normalized = '/$normalized';
    }
    if (normalized.startsWith('/products/')) {
      normalized = '/uploads$normalized';
    }
    if (!normalized.startsWith('/uploads/')) {
      return '';
    }
    return normalized;
  }

  static String resolveMediaUrl(String? path) {
    if (path == null || path.isEmpty) return '';
    if (path.startsWith('http')) {
      return _rewriteUploadsOrigin(path);
    }

    final uploadPath = normalizeUploadPath(path);
    if (uploadPath.isNotEmpty) {
      return '$mediaBaseUrl$uploadPath';
    }

    final legacy = path.startsWith('/') ? path : '/$path';
    if (legacy.startsWith('/uploads/')) {
      return '$mediaBaseUrl$legacy';
    }

    // Bare filename from catalogue (e.g. CREME-A-RASER-90GR.png)
    if (!path.contains('/')) {
      return '$mediaBaseUrl/uploads/products/$path';
    }
    return '';
  }

  /// Media CDN first, then API origin — used when uploads 404 on :8034.
  static List<String> resolveNetworkUrls(String? path) {
    final trimmed = path?.trim();
    if (trimmed == null || trimmed.isEmpty) return [];
    if (trimmed.startsWith('assets/')) return [];

    if (trimmed.startsWith('http')) {
      final rewritten = _rewriteUploadsOrigin(trimmed);
      return _uniqueUrls([rewritten, trimmed]);
    }

    final uploadPath = normalizeUploadPath(trimmed);
    if (uploadPath.isNotEmpty) {
      return _uniqueUrls([
        '$mediaBaseUrl$uploadPath',
        '$serverBaseUrl$uploadPath',
      ]);
    }

    final legacy = trimmed.startsWith('/') ? trimmed : '/$trimmed';
    if (legacy.startsWith('/uploads/')) {
      return _uniqueUrls([
        '$mediaBaseUrl$legacy',
        '$serverBaseUrl$legacy',
      ]);
    }

    if (!trimmed.contains('/')) {
      final productPath = '/uploads/products/$trimmed';
      return _uniqueUrls([
        '$mediaBaseUrl$productPath',
        '$serverBaseUrl$productPath',
      ]);
    }

    // Relative paths like products/xxx.png already normalized above; last resort.
    final guessed = trimmed.startsWith('/') ? trimmed : '/$trimmed';
    return _uniqueUrls([
      '$mediaBaseUrl$guessed',
      '$serverBaseUrl$guessed',
      '$mediaBaseUrl/uploads$guessed',
      '$serverBaseUrl/uploads$guessed',
    ]);
  }

  static List<String> _uniqueUrls(Iterable<String> urls) {
    final seen = <String>{};
    final result = <String>[];
    for (final url in urls) {
      if (url.isEmpty || !seen.add(url)) continue;
      result.add(url);
    }
    return result;
  }

  static String _rewriteUploadsOrigin(String url) {
    try {
      final uri = Uri.parse(url);
      if (uri.path.startsWith('/uploads/') &&
          uri.host == Uri.parse(serverBaseUrl).host &&
          uri.port == Uri.parse(serverBaseUrl).port) {
        return Uri.parse(mediaBaseUrl)
            .replace(path: uri.path, query: uri.query)
            .toString();
      }
    } catch (_) {}
    return url;
  }
}
