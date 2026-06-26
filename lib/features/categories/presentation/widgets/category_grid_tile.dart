import 'package:flutter/material.dart';
import 'package:my_madec/features/categories/presentation/widgets/category_grid_image.dart';
import 'package:my_madec/features/categories/presentation/widgets/category_image_overlays.dart';

class CategoryGridTile extends StatelessWidget {
  const CategoryGridTile({
    super.key,
    required this.name,
    required this.image,
    required this.onTap,
  });

  final String name;
  final String? image;
  final VoidCallback onTap;

  static const _titleStyle = TextStyle(
    color: Colors.white,
    fontSize: 16,
    fontFamily: 'Inter',
    fontWeight: FontWeight.w800,
    height: 1.11,
    letterSpacing: -0.40,
  );

  @override
  Widget build(BuildContext context) {
    final hasImage = image != null && image!.isNotEmpty;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(9),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(9),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (hasImage)
                Image(
                  image: CategoryGridImage.resolve(image),
                  fit: BoxFit.cover,
                )
              else
                const ColoredBox(color: Color(0xFFE2EAEE)),
              CategoryImageOverlays.top(),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Align(
                  alignment: Alignment.topLeft,
                  child: Text(name, style: _titleStyle),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
