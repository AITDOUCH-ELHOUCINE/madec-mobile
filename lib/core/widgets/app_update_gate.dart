import 'package:flutter/material.dart';
import 'package:my_madec/core/di/service_locator.dart';
import 'package:my_madec/core/l10n/l10n_extensions.dart';
import 'package:my_madec/core/models/app_update_config.dart';
import 'package:my_madec/core/theme/app_colors.dart';

/// Checks for mandatory / optional updates on launch and when app resumes.
class AppUpdateGate extends StatefulWidget {
  const AppUpdateGate({required this.child, super.key});

  final Widget child;

  @override
  State<AppUpdateGate> createState() => _AppUpdateGateState();
}

class _AppUpdateGateState extends State<AppUpdateGate> with WidgetsBindingObserver {
  AppUpdateCheckResult? _required;
  bool _optionalShown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _runCheck());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _runCheck(showOptionalDialog: true);
    }
  }

  Future<void> _runCheck({bool showOptionalDialog = false}) async {
    final result = await ServiceLocator.appUpdateService.check();
    if (!mounted) return;

    if (result.isRequired) {
      setState(() => _required = result);
      return;
    }

    setState(() => _required = null);

    if (result.isOptional &&
        showOptionalDialog &&
        !_optionalShown &&
        result.config != null) {
      _optionalShown = true;
      await _showOptionalDialog(result);
    }
  }

  Future<void> _showOptionalDialog(AppUpdateCheckResult result) async {
    if (!mounted || result.config == null) return;
    final config = result.config!;
    final strings = context.s;
    final locale = Localizations.localeOf(context).languageCode;
    final custom = ServiceLocator.appUpdateService.messageFor(config, locale);
    final message = custom.isNotEmpty
        ? custom
        : strings.get('update_optional_message');

    final update = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => AlertDialog(
        title: Text(strings.get('update_optional_title')),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(strings.get('update_later')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(strings.get('update_now')),
          ),
        ],
      ),
    );

    if (!mounted) return;
    if (update == true) {
      await ServiceLocator.appUpdateService.performUpdate(
        config,
        force: false,
      );
    } else {
      await ServiceLocator.appUpdateService.dismissOptional(config);
    }
  }

  Future<void> _onRequiredUpdate() async {
    final config = _required?.config;
    if (config == null) return;
    await ServiceLocator.appUpdateService.performUpdate(config, force: true);
  }

  @override
  Widget build(BuildContext context) {
    final required = _required;
    if (required != null && required.isRequired && required.config != null) {
      return _ForceUpdateScreen(
        result: required,
        onUpdate: _onRequiredUpdate,
      );
    }

    return widget.child;
  }
}

class _ForceUpdateScreen extends StatelessWidget {
  const _ForceUpdateScreen({
    required this.result,
    required this.onUpdate,
  });

  final AppUpdateCheckResult result;
  final VoidCallback onUpdate;

  @override
  Widget build(BuildContext context) {
    final strings = context.s;
    final config = result.config!;
    final locale = Localizations.localeOf(context).languageCode;
    final custom = ServiceLocator.appUpdateService.messageFor(config, locale);
    final message = custom.isNotEmpty
        ? custom
        : strings.get('update_required_message');

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.system_update_alt,
                size: 72,
                color: AppColors.primary,
              ),
              const SizedBox(height: 24),
              Text(
                strings.get('update_required_title'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  height: 1.45,
                  color: Color(0xFF4A4A4A),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                strings.get('update_version_info', params: {
                  'current': result.currentVersion,
                  'latest': config.latestVersion,
                }),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF7C7C7C),
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: onUpdate,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(strings.get('update_now')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
