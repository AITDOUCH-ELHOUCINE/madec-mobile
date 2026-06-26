import 'package:flutter/material.dart';
import 'package:my_madec/core/l10n/app_strings.dart';
import 'package:my_madec/core/services/connectivity_service.dart';
import 'package:my_madec/core/theme/app_colors.dart';
import 'package:my_madec/core/theme/app_theme_extension.dart';

/// MOB-18 — Blocking overlay when the device is offline.
class OfflineOverlay extends StatelessWidget {
  const OfflineOverlay({
    required this.connectivity,
    required this.child,
    super.key,
  });

  final ConnectivityService connectivity;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: connectivity.isOnline,
      builder: (context, online, child) {
        return Stack(
          fit: StackFit.expand,
          children: [
            ?child,
            if (!online)
              Positioned.fill(
                child: _OfflineBlocker(onRetry: connectivity.refresh),
              ),
          ],
        );
      },
      child: child,
    );
  }
}

class OfflineMessageCard extends StatelessWidget {
  const OfflineMessageCard({
    super.key,
    this.onRetry,
    this.compact = false,
  });

  final VoidCallback? onRetry;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final strings = AppStringsScope.of(context);
    final colors = context.appColors;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.wifi_off_rounded,
          size: compact ? 40 : 56,
          color: AppColors.primary,
        ),
        SizedBox(height: compact ? 12 : 16),
        Text(
          strings.get('offline_title'),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: compact ? 18 : 20,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          strings.get('offline_message'),
          textAlign: TextAlign.center,
          style: TextStyle(
            color: colors.textSecondary,
            fontSize: compact ? 14 : 15,
            height: 1.4,
          ),
        ),
        if (onRetry != null) ...[
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded, size: 20),
            label: Text(strings.get('offline_retry')),
          ),
        ],
      ],
    );
  }
}

class _OfflineBlocker extends StatelessWidget {
  const _OfflineBlocker({required this.onRetry});

  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Material(
      color: Colors.black.withValues(alpha: 0.72),
      child: SafeArea(
        child: Center(
          child: Container(
            margin: const EdgeInsets.all(24),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: OfflineMessageCard(
              onRetry: () => onRetry(),
            ),
          ),
        ),
      ),
    );
  }
}
