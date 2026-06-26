import 'package:flutter/material.dart';
import 'package:my_madec/core/widgets/app_page_placeholder.dart';

class ProductsListPage extends StatelessWidget {
  const ProductsListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppPagePlaceholder(
      title: 'ProductsList',
      subtitle: 'Liste produits (UI only)',
    );
  }
}
