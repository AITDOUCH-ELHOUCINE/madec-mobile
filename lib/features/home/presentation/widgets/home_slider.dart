import 'dart:async';

import 'package:flutter/material.dart';
import 'package:my_madec/core/theme/app_colors.dart';
import 'package:my_madec/core/widgets/product_image_provider.dart';
import 'package:my_madec/features/dashboard/domain/entities/dashboard_entity.dart';

/// Figma Group427319061 — bannière 382×188, radius 9, bloc total 206.
const _bannerHeight = 188.0;
const _sectionHeight = 206.0;
const _bannerRadius = 9.0;

class HomeSlider extends StatefulWidget {
  const HomeSlider({super.key, this.banners = const []});

  final List<BannerEntity> banners;

  @override
  State<HomeSlider> createState() => _HomeSliderState();
}

class _HomeSliderState extends State<HomeSlider> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  Timer? _timer;

  static const _fallbackAssets = [
    'assets/images/image slide 1.png',
    'assets/images/image slide 2.png',
    'assets/images/image slide 3.png',
  ];

  List<_SlideItem> get _slides {
    final fromApi = widget.banners
        .map((b) {
          final url = b.imageUrl;
          if (url == null || url.isEmpty) return null;
          return _SlideItem.network(url);
        })
        .whereType<_SlideItem>()
        .toList();
    if (fromApi.isNotEmpty) return fromApi;
    return _fallbackAssets.map(_SlideItem.asset).toList();
  }

  @override
  void initState() {
    super.initState();
    _startAutoplay();
  }

  @override
  void didUpdateWidget(covariant HomeSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.banners != widget.banners) {
      _currentPage = 0;
      if (_pageController.hasClients) _pageController.jumpToPage(0);
    }
  }

  void _startAutoplay() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!_pageController.hasClients || _slides.length < 2) return;
      final next = (_currentPage + 1) % _slides.length;
      _pageController.animateToPage(
        next,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final slides = _slides;
    if (slides.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SizedBox(
        width: double.infinity,
        height: _sectionHeight,
        child: Stack(
          children: [
            Positioned(
              left: 0,
              top: 0,
              right: 0,
              height: _bannerHeight,
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemCount: slides.length,
                itemBuilder: (context, index) =>
                    _SlideCard(item: slides[index]),
              ),
            ),
            if (slides.length > 1)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: _sectionHeight - _bannerHeight,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(slides.length, (i) {
                    final active = _currentPage == i;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: active ? 24 : 8,
                      height: 8,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: active
                            ? AppColors.primary
                            : AppColors.primary.withValues(alpha: 0.3),
                      ),
                    );
                  }),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SlideItem {
  const _SlideItem._({required this.source, required this.isNetwork});

  factory _SlideItem.network(String url) =>
      _SlideItem._(source: url, isNetwork: true);

  factory _SlideItem.asset(String asset) =>
      _SlideItem._(source: asset, isNetwork: false);

  final String source;
  final bool isNetwork;
}

class _SlideCard extends StatelessWidget {
  const _SlideCard({required this.item});

  final _SlideItem item;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(_bannerRadius),
      child: SizedBox(
        width: double.infinity,
        height: _bannerHeight,
        child: item.isNetwork
            ? Image.network(
                item.source,
                fit: BoxFit.cover,
                width: double.infinity,
                height: _bannerHeight,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return const Center(child: CircularProgressIndicator());
                },
                errorBuilder: (_, __, ___) => Image(
                  image: ProductImageProvider.resolve(null),
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: _bannerHeight,
                ),
              )
            : Image.asset(
                item.source,
                fit: BoxFit.cover,
                width: double.infinity,
                height: _bannerHeight,
                errorBuilder: (_, __, ___) => Image(
                  image: ProductImageProvider.resolve(null),
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: _bannerHeight,
                ),
              ),
      ),
    );
  }
}
