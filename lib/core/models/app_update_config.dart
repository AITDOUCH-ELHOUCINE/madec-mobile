import 'package:equatable/equatable.dart';

enum AppUpdateSeverity { none, optional, required }

class AppUpdateConfig extends Equatable {
  const AppUpdateConfig({
    required this.minVersion,
    required this.latestVersion,
    required this.forceUpdate,
    required this.messageFr,
    required this.messageAr,
    required this.playStoreUrl,
    required this.appStoreUrl,
  });

  final String minVersion;
  final String latestVersion;
  final bool forceUpdate;
  final String messageFr;
  final String messageAr;
  final String playStoreUrl;
  final String appStoreUrl;

  factory AppUpdateConfig.fromJson(Map<String, dynamic> json) {
    return AppUpdateConfig(
      minVersion: json['min_version'] as String? ?? '0.0.0',
      latestVersion: json['latest_version'] as String? ?? '0.0.0',
      forceUpdate: json['force_update'] as bool? ?? false,
      messageFr: json['message_fr'] as String? ?? '',
      messageAr: json['message_ar'] as String? ?? '',
      playStoreUrl: json['play_store_url'] as String? ?? '',
      appStoreUrl: json['app_store_url'] as String? ?? '',
    );
  }

  @override
  List<Object?> get props => [
        minVersion,
        latestVersion,
        forceUpdate,
        messageFr,
        messageAr,
        playStoreUrl,
        appStoreUrl,
      ];
}

class AppUpdateCheckResult extends Equatable {
  const AppUpdateCheckResult({
    required this.severity,
    this.config,
    this.currentVersion = '',
  });

  const AppUpdateCheckResult.none()
      : severity = AppUpdateSeverity.none,
        config = null,
        currentVersion = '';

  final AppUpdateSeverity severity;
  final AppUpdateConfig? config;
  final String currentVersion;

  bool get isRequired => severity == AppUpdateSeverity.required;
  bool get isOptional => severity == AppUpdateSeverity.optional;

  @override
  List<Object?> get props => [severity, config, currentVersion];
}
