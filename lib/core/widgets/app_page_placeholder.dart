import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:my_madec/core/l10n/l10n_extensions.dart';
import 'package:my_madec/core/theme/app_spacing.dart';
import 'package:my_madec/core/widgets/app_header.dart';

class AppPagePlaceholder extends StatelessWidget {
  const AppPagePlaceholder({
    required this.title,
    required this.subtitle,
    this.showBackArrow = true,
    super.key,
  });

  final String title;
  final String subtitle;
  final bool showBackArrow;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppHeader(
        onBackPressed: () {
          if (context.canPop()) {
            context.pop();
            return;
          }
          context.go('/home');
        },
        onSearchPressed: () {},
        showBackArrow: showBackArrow,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Text(
            subtitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
      ),
    );
  }
}
