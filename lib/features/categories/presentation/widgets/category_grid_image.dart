import 'package:cached_network_image/cached_network_image.dart';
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

  static String? _networkUrl(String? image) {
    if (image == null || image.isEmpty) return null;
    if (image.startsWith('http')) return image;
    if (image.startsWith('/')) return AppConfig.resolveMediaUrl(image);
    return null;
  }

  /// Downloads a picture ahead of time, so the categories tab opens with it.
  static void precache(BuildContext context, String? image) {
    final url = _networkUrl(image);
    if (url == null) return;
    precacheImage(
      CachedNetworkImageProvider(url),
      context,
      onError: (_, _) {},
    );
  }

  /// Image with automatic fallback to [CategoryMapper.defaultImageAsset].
  ///
  /// Network images go through [CachedNetworkImage] (disk + memory cache) so
  /// they don't re-fetch and flicker every time the surrounding widget
  /// rebuilds — e.g. navigating away from and back to the categories tab.
  static Widget build({
    required String? image,
    BoxFit fit = BoxFit.contain,
    double? width,
    double? height,
  }) {
    final url = _networkUrl(image);
    if (url != null) {
      return CachedNetworkImage(
        imageUrl: url,
        fit: fit,
        width: width,
        height: height,
        fadeInDuration: const Duration(milliseconds: 150),
        placeholder: (_, __) => Image.asset(
          CategoryMapper.defaultImageAsset,
          fit: fit,
          width: width,
          height: height,
        ),
        errorWidget: (_, __, ___) => Image.asset(
          CategoryMapper.defaultImageAsset,
          fit: fit,
          width: width,
          height: height,
        ),
      );
    }

    return Image(
      image: resolve(image),
      fit: fit,
      width: width,
      height: height,
      errorBuilder: (_, _, _) => Image.asset(
        CategoryMapper.defaultImageAsset,
        fit: fit,
        width: width,
        height: height,
      ),
    );
  }
}
