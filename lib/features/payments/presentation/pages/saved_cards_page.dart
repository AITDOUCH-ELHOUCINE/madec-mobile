import 'package:flutter/material.dart';
import 'package:my_madec/core/widgets/app_page_placeholder.dart';

class SavedCardsPage extends StatelessWidget {
  const SavedCardsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppPagePlaceholder(
      title: 'SavedCards',
      subtitle: 'Cartes enregistrees (UI only)',
    );
  }
}
