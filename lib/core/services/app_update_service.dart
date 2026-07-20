import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:my_madec/core/config/app_config.dart';
import 'package:my_madec/core/data/datasources/app_update_remote_datasource.dart';
import 'package:my_madec/core/models/app_update_config.dart';
import 'package:my_madec/core/utils/version_utils.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class AppUpdateService {
  AppUpdateService({
    required AppUpdateRemoteDataSource remote,
    SharedPreferences? prefs,
  })  : _remote = remote,
        _prefs = prefs;

  final AppUpdateRemoteDataSource _remote;
  SharedPreferences? _prefs;

  static const _dismissedKey = 'app_update_dismissed_version';

  Future<SharedPreferences> get _preferences async =>
      _prefs ??= await SharedPreferences.getInstance();

  Future<AppUpdateCheckResult> check() async {
    if (kDebugMode) {
      return AppUpdateCheckResult.none();
    }
    try {
      final package = await PackageInfo.fromPlatform();
      final current = package.version;
      final config = await _remote.fetchPolicy();
      final severity = _severityFor(current, config);

      if (severity == AppUpdateSeverity.none) {
        return AppUpdateCheckResult.none();
      }

      if (severity == AppUpdateSeverity.optional) {
        final prefs = await _preferences;
        final dismissed = prefs.getString(_dismissedKey);
        if (dismissed == config.latestVersion) {
          return AppUpdateCheckResult.none();
        }
      }

      return AppUpdateCheckResult(
        severity: severity,
        config: config,
        currentVersion: current,
      );
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('AppUpdateService.check failed: $e\n$st');
      }
      return AppUpdateCheckResult.none();
    }
  }

  AppUpdateSeverity _severityFor(String current, AppUpdateConfig config) {
    if (VersionUtils.isBelow(current, config.minVersion)) {
      return AppUpdateSeverity.required;
    }
    if (config.forceUpdate &&
        VersionUtils.isBelow(current, config.latestVersion)) {
      return AppUpdateSeverity.required;
    }
    if (VersionUtils.isBelow(current, config.latestVersion)) {
      return AppUpdateSeverity.optional;
    }
    return AppUpdateSeverity.none;
  }

  String messageFor(AppUpdateConfig config, String languageCode) {
    if (languageCode == 'ar') {
      final ar = config.messageAr.trim();
      if (ar.isNotEmpty) return ar;
    }
    final fr = config.messageFr.trim();
    if (fr.isNotEmpty) return fr;
    return '';
  }

  String storeUrlFor(AppUpdateConfig config) {
    if (Platform.isIOS) {
      final ios = config.appStoreUrl.trim();
      if (ios.isNotEmpty) return ios;
      return AppConfig.appStoreUrl;
    }
    final android = config.playStoreUrl.trim();
    if (android.isNotEmpty) return android;
    return AppConfig.playStoreUrl;
  }

  Future<void> dismissOptional(AppUpdateConfig config) async {
    final prefs = await _preferences;
    await prefs.setString(_dismissedKey, config.latestVersion);
  }

  /// Schémas autorisés pour l'ouverture d'un lien de mise à jour.
  /// Empêche l'injection d'une URL malveillante via la réponse serveur (MITM).
  static const _allowedStoreSchemes = {
    'https',
    'market', // Google Play
    'itms-apps', // App Store
  };

  Future<bool> openStore(AppUpdateConfig config) async {
    final url = storeUrlFor(config);
    if (url.isEmpty) return false;
    final uri = Uri.tryParse(url);
    if (uri == null || !_allowedStoreSchemes.contains(uri.scheme.toLowerCase())) {
      return false;
    }
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  /// Google Play in-app update (Android only). Falls back to store URL on failure.
  Future<bool> tryNativeUpdate({required bool immediate}) async {
    if (!Platform.isAndroid) return false;
    try {
      final info = await InAppUpdate.checkForUpdate();
      if (info.updateAvailability != UpdateAvailability.updateAvailable) {
        return false;
      }
      if (immediate) {
        await InAppUpdate.performImmediateUpdate();
      } else if (info.flexibleUpdateAllowed) {
        await InAppUpdate.startFlexibleUpdate();
        await InAppUpdate.completeFlexibleUpdate();
      } else if (info.immediateUpdateAllowed) {
        await InAppUpdate.performImmediateUpdate();
      } else {
        return false;
      }
      return true;
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('InAppUpdate failed: $e\n$st');
      }
      return false;
    }
  }

  Future<void> performUpdate(AppUpdateConfig config, {required bool force}) async {
    final native = await tryNativeUpdate(immediate: force);
    if (!native) {
      await openStore(config);
    }
  }
}
