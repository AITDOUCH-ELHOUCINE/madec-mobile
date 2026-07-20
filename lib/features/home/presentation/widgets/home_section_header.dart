import 'package:flutter/material.dart';
import 'package:my_madec/core/l10n/app_locale.dart';
import 'package:my_madec/core/l10n/l10n_extensions.dart';

/// Figma home section title row: 20px w500 title + 14px w500 « Tout voir ».
class HomeSectionHeader extends StatelessWidget {
  const HomeSectionHeader({
    required this.title,
    this.onSeeAll,
    this.padding,
    super.key,
  });

  final String title;
  final VoidCallback? onSeeAll;
  final EdgeInsetsGeometry? padding;

  static const titleStyle = TextStyle(
    color: Color(0xFF181725),
    fontSize: 20,
    fontFamily: 'Inter',
    fontWeight: FontWeight.w500,
    height: 1.2,
  );

  static const seeAllStyle = TextStyle(
    color: Color(0xFF00578F),
    fontSize: 14,
    fontFamily: 'Inter',
    fontWeight: FontWeight.w500,
    height: 1.43,
  );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(title, style: titleStyle)),
          if (onSeeAll != null)
            InkWell(
              onTap: onSeeAll,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(context.s.get('common_see_all'), style: seeAllStyle),
                  const SizedBox(width: 4),
                  Icon(
                    AppLocale.forwardChevron(context),
                    size: 14,
                    color: Color(0xFF00578F),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
