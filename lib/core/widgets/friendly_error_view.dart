import 'package:flutter/material.dart';
import 'package:my_madec/core/l10n/app_strings.dart';
import 'package:my_madec/core/network/api_error_mapper.dart';
import 'package:my_madec/core/theme/app_colors.dart';
import 'package:my_madec/core/theme/app_theme_extension.dart';

/// Simple, user-friendly error screen — no technical messages.
class FriendlyErrorView extends StatelessWidget {
  const FriendlyErrorView({
    required this.message,
    this.onRetry,
    this.category,
    this.compact = false,
    super.key,
  });

  final String message;
  final VoidCallback? onRetry;
  final ApiErrorCategory? category;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final strings = AppStringsScope.of(context);
    final colors = context.appColors;
    final kind = category ?? _inferCategory(message);

    final icon = switch (kind) {
      ApiErrorCategory.connection => Icons.wifi_off_rounded,
      ApiErrorCategory.server => Icons.cloud_off_rounded,
      ApiErrorCategory.business => Icons.info_outline_rounded,
    };

    final title = switch (kind) {
      ApiErrorCategory.connection => strings.get('error_connection_title'),
      ApiErrorCategory.server => strings.get('error_server_title'),
      ApiErrorCategory.business => strings.get('error_load_title'),
    };

    return Padding(
      padding: EdgeInsets.all(compact ? 16 : 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: compact ? 40 : 52,
            color: AppColors.primary,
          ),
          SizedBox(height: compact ? 12 : 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: compact ? 17 : 18,
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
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
      ),
    );
  }

  ApiErrorCategory _inferCategory(String message) {
    final lower = message.toLowerCase();
    if (lower.contains('connexion') || lower.contains('internet')) {
      return ApiErrorCategory.connection;
    }
    if (lower.contains('indisponible') || lower.contains('serveur')) {
      return ApiErrorCategory.server;
    }
    return ApiErrorCategory.business;
  }
}
