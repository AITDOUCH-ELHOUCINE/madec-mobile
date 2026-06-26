import 'package:flutter/material.dart';
import 'package:my_madec/core/config/app_config.dart';
import 'package:my_madec/features/categories/data/mappers/category_mapper.dart';

class CategoryGridImage {
  static ImageProvider resolve(String? image) {
    if (image != null && image.isNotEmpty) {
      if (image.startsWith('http')) return NetworkImage(image);
      if (image.startsWith('assets/')) return AssetImage(image);
      if (image.startsWith('/')) {
        return NetworkImage(AppConfig.resolveMediaUrl(image));
      }
      return AssetImage('assets/images/$image');
    }
    return const AssetImage(CategoryMapper.defaultImageAsset);
  }
}
