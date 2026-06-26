import 'package:flutter/material.dart';
import 'package:my_madec/core/l10n/l10n_extensions.dart';
import 'package:my_madec/core/widgets/app_page_placeholder.dart';

class ProductDetailPage extends StatelessWidget {
  const ProductDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPagePlaceholder(
      title: 'ProductDetail',
      subtitle: context.s.get('product_detail_subtitle'),
    );
  }
}
