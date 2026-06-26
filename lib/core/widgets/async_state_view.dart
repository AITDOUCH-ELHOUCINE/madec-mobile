import 'package:flutter/material.dart';
import 'package:my_madec/core/l10n/l10n_extensions.dart';
import 'package:my_madec/core/theme/app_theme_extension.dart';
import 'package:my_madec/core/widgets/friendly_error_view.dart';

class AsyncStateView extends StatelessWidget {
  const AsyncStateView({
    super.key,
    required this.isLoading,
    required this.errorMessage,
    required this.isEmpty,
    required this.contentBuilder,
    this.onRetry,
    this.emptyMessage,
  });

  final bool isLoading;
  final String? errorMessage;
  final bool isEmpty;
  final WidgetBuilder contentBuilder;
  final VoidCallback? onRetry;
  final String? emptyMessage;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (errorMessage != null) {
      return Center(
        child: FriendlyErrorView(
          message: errorMessage!,
          onRetry: onRetry,
        ),
      );
    }
    if (isEmpty) {
      return Center(
        child: Text(
          emptyMessage ?? context.s.get('common_empty_data'),
          style: TextStyle(color: context.appColors.textSecondary),
        ),
      );
    }
    return contentBuilder(context);
  }
}
