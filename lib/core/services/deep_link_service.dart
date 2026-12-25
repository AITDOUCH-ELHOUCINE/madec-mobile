import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Handles custom-scheme and https reset-password deep links.
///
/// Supported:
/// - `mymadec://reset-password?token=...`
/// - `mymadec://login`
/// - `https://mymadec.madec.ma/reset-password?token=...`
class DeepLinkService with WidgetsBindingObserver {
  DeepLinkService();

  final AppLinks _appLinks = AppLinks();
  StreamSubscription<Uri>? _sub;
  GoRouter? _router;

  void setRouter(GoRouter router) {
    _router = router;
  }

  /// The engine also forwards a warm-start `mymadec://reset-password?token=...`
  /// to the router. go_router 13 calls `Uri.origin` on URIs with an empty path,
  /// which throws for a custom scheme, so the link was lost while the app was
  /// open. Consume custom-scheme links here (we are registered before the
  /// router) — app_links delivers them to [_handle] anyway.
  @override
  Future<bool> didPushRouteInformation(RouteInformation routeInformation) async {
    return routeInformation.uri.scheme.toLowerCase() == 'mymadec';
  }

  Future<void> start() async {
    WidgetsBinding.instance.addObserver(this);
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
    WidgetsBinding.instance.removeObserver(this);
    await _sub?.cancel();
    _sub = null;
  }
}
