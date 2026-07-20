import 'package:flutter/material.dart';
import 'package:my_madec/core/theme/app_colors.dart';
import 'package:my_madec/features/categories/presentation/widgets/category_grid_image.dart';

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

  static const _imageRadius = 12.0;
  static const _imageBg = Color(0xFFF3F4F6);

  static TextStyle _titleStyle(String name) {
    final compact = name.length > 16;
    return TextStyle(
      color: AppColors.primary,
      fontSize: compact ? 11 : 12,
      fontFamily: 'Inter',
      fontWeight: FontWeight.w600,
      height: 1.25,
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasImage = image != null && image!.isNotEmpty;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(_imageRadius),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 1),
            child: AspectRatio(
              aspectRatio: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: _imageBg,
                  borderRadius: BorderRadius.circular(_imageRadius),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(_imageRadius),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: hasImage
                        ? Image(
                            image: CategoryGridImage.resolve(image),
                            fit: BoxFit.contain,
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: _titleStyle(name),
          ),
        ],
      ),
    );
  }
}
