import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

/// Handles custom-scheme and https reset-password deep links.
///
/// Supported:
/// - `mymadec://reset-password?token=...`
/// - `mymadec://login`
/// - `https://mymadec.madec.ma/reset-password?token=...`
class DeepLinkService {
  DeepLinkService();

  final AppLinks _appLinks = AppLinks();
  StreamSubscription<Uri>? _sub;
  GoRouter? _router;

  void setRouter(GoRouter router) {
    _router = router;
  }

  Future<void> start() async {
    try {
      final initial = await _appLinks.getInitialLink();
      if (initial != null) {
        _handle(initial);
      }
    } catch (e) {
      debugPrint('DeepLink initial error: $e');
    }

    await _sub?.cancel();
    _sub = _appLinks.uriLinkStream.listen(
      _handle,
      onError: (Object e) => debugPrint('DeepLink stream error: $e'),
    );
  }

  void _handle(Uri uri) {
    final location = locationFromUri(uri);
    if (location == null) return;
    final router = _router;
    if (router == null) return;
    // Defer until after first frame so GoRouter is ready.
    scheduleMicrotask(() => router.go(location));
  }

  /// Returns go_router location or null if URI is unrelated.
  static String? locationFromUri(Uri uri) {
    final scheme = uri.scheme.toLowerCase();
    final host = uri.host.toLowerCase();
    final path = uri.path;
    final token = uri.queryParameters['token']?.trim();

    if (scheme == 'mymadec' && host == 'login') return '/login';

    final isCustomReset = scheme == 'mymadec' &&
        (host == 'reset-password' ||
            path == '/reset-password' ||
            path.endsWith('/reset-password'));

    final isHttpsReset = (scheme == 'https' || scheme == 'http') &&
        host == 'mymadec.madec.ma' &&
        (path == '/reset-password' || path.startsWith('/reset-password'));

    if (!isCustomReset && !isHttpsReset) return null;

    if (token != null && token.isNotEmpty) {
      return '/reset-password?token=${Uri.encodeComponent(token)}';
    }
    return '/reset-password';
  }

  Future<void> dispose() async {
    await _sub?.cancel();
    _sub = null;
  }
}
