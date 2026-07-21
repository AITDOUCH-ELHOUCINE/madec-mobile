import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:my_madec/core/config/app_config.dart';
import 'package:my_madec/core/theme/app_theme_extension.dart';

/// Resolves product image paths (API uploads, assets, URLs) with a shared fallback.
class ProductImageProvider {
  ProductImageProvider._();

  static const defaultAsset = 'assets/images/default_product.png';
  static const imageBackground = Colors.white;

  static ImageProvider resolve(String? image) {
    final path = image?.trim();
    if (path == null || path.isEmpty) {
      return const AssetImage(defaultAsset);
    }
    if (path.startsWith('http')) {
      return NetworkImage(AppConfig.resolveMediaUrl(path));
    }
    if (path.startsWith('assets/')) {
      return AssetImage(path);
    }
    final mediaUrl = AppConfig.resolveMediaUrl(path);
    if (mediaUrl.isNotEmpty) {
      return NetworkImage(mediaUrl);
    }
    return AssetImage('assets/images/$path');
  }
}

/// Network-aware thumbnail with CDN/API fallback and placeholder on 404.
class ProductThumbnail extends StatefulWidget {
  const ProductThumbnail({
    required this.imagePath,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.borderRadius,
    this.backgroundColor,
    super.key,
  });

  final String? imagePath;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final Color? backgroundColor;

  @override
  State<ProductThumbnail> createState() => _ProductThumbnailState();
}

class _ProductThumbnailState extends State<ProductThumbnail> {
  int _urlIndex = 0;

  @override
  void didUpdateWidget(ProductThumbnail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imagePath != widget.imagePath) {
      _urlIndex = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final bg = widget.backgroundColor ?? ProductImageProvider.imageBackground;
    final child = _buildImage(context, colors);

    return Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: widget.borderRadius ?? BorderRadius.circular(6),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }

  Widget _buildImage(BuildContext context, AppThemeExtension colors) {
    final path = widget.imagePath?.trim();
    if (path == null || path.isEmpty) {
      return _placeholder(colors);
    }
    if (path.startsWith('assets/')) {
      return Image.asset(
        path,
        fit: widget.fit,
        width: widget.width,
        height: widget.height,
        errorBuilder: (_, _, _) => _placeholder(colors),
      );
    }

    final urls = AppConfig.resolveNetworkUrls(path);
    if (urls.isEmpty || _urlIndex >= urls.length) {
      return Image.asset(
        ProductImageProvider.defaultAsset,
        fit: widget.fit,
        width: widget.width,
        height: widget.height,
        errorBuilder: (_, _, _) => _placeholder(colors),
      );
    }

    // Downsampling : décode l'image à la taille d'affichage réelle (× DPR)
    // pour limiter la mémoire et le jank au défilement des grilles.
    // Skip when width/height is infinity (e.g. double.infinity) — .round() would throw.
    final dpr = MediaQuery.of(context).devicePixelRatio;
    final memWidth = _memCachePx(widget.width, dpr);
    final memHeight = _memCachePx(widget.height, dpr);

    return CachedNetworkImage(
      imageUrl: urls[_urlIndex],
      fit: widget.fit,
      width: widget.width?.isFinite == true ? widget.width : null,
      height: widget.height?.isFinite == true ? widget.height : null,
      memCacheWidth: memWidth,
      memCacheHeight: memHeight,
      fadeInDuration: const Duration(milliseconds: 150),
      placeholder: (_, __) => _placeholder(colors),
      errorWidget: (_, __, ___) {
        if (_urlIndex + 1 < urls.length) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            setState(() => _urlIndex++);
          });
        }
        return _placeholder(colors);
      },
    );
  }

  static int? _memCachePx(double? size, double dpr) {
    if (size == null || !size.isFinite || size <= 0) return null;
    return (size * dpr).round();
  }

  Widget _placeholder(AppThemeExtension colors) {
    return Image.asset(
      ProductImageProvider.defaultAsset,
      fit: widget.fit,
      width: widget.width,
      height: widget.height,
      errorBuilder: (_, _, _) => Center(
        child: Icon(
          Icons.image_outlined,
          color: colors.textMuted,
          size: 22,
        ),
      ),
    );
  }
}
