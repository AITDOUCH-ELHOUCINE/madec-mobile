import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:my_madec/core/theme/app_colors.dart';
import 'package:my_madec/core/l10n/l10n_extensions.dart';
import 'package:my_madec/core/theme/app_radius.dart';
import 'package:my_madec/core/theme/app_spacing.dart';
import 'package:my_madec/core/theme/app_theme_extension.dart';
import 'package:my_madec/core/widgets/plafond_blocked_chip.dart';
import 'package:my_madec/core/widgets/app_scaffold.dart';
import 'package:my_madec/core/widgets/app_side_drawer.dart';
import 'package:my_madec/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:my_madec/features/notifications/presentation/bloc/notifications_bloc.dart';

class MainShellPage extends StatelessWidget {
  const MainShellPage({required this.child, super.key});

  final Widget child;

  int _locationToIndex(String location) {
    if (location.startsWith('/catalogue')) return 1;
    if (location.startsWith('/promotions')) return 2;
    if (location.startsWith('/search')) return 2;
    if (location.startsWith('/profile')) return 3;
    if (location.startsWith('/cart')) return 4;
    return 0;
  }

  /// Opens a tab; tapping the current one returns to its first page.
  void _openTab(
    BuildContext context,
    String location,
    bool isCurrent,
    String root,
  ) {
    if (!isCurrent) {
      context.push(root);
    } else if (location != root) {
      context.go(root);
    }
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    final currentIndex = _locationToIndex(location);
    final colors = context.appColors;
    final s = context.s;

    return Scaffold(
      key: AppScaffold.shellKey,
      drawer: const AppSideDrawer(),
      body: child,
      bottomNavigationBar: ColoredBox(
        color: colors.surface,
        child: SafeArea(
          top: false,
          // Respect Android gesture / 3-button nav insets; keep design padding as-is.
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const PlafondBlockedChip(),
              Container(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.md,
                  AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: colors.surface,
                  border: Border(
                    top: BorderSide(color: colors.border),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _BottomNavItem(
                      label: s.get('nav_home'),
                      iconAsset: 'assets/icons/navigation-bar/home.svg',
                      activeIconAsset:
                          'assets/icons/navigation-bar/home-active.svg',
                      isActive: currentIndex == 0,
                      onTap: () {
                        _openTab(context, location, currentIndex == 0, '/home');
                      },
                    ),
                    _BottomNavItem(
                      label: s.get('nav_categories'),
                      iconAsset: 'assets/icons/navigation-bar/categories.svg',
                      activeIconAsset:
                          'assets/icons/navigation-bar/store-active.svg',
                      isActive: currentIndex == 1,
                      onTap: () {
                        _openTab(context, location, currentIndex == 1, '/catalogue');
                      },
                    ),
                    _BottomNavItem(
                      label: s.get('nav_promotions'),
                      iconAsset: 'assets/icons/navigation-bar/promotions.svg',
                      isActive: currentIndex == 2,
                      isPromotions: true,
                      onTap: () {
                        _openTab(context, location, currentIndex == 2, '/promotions');
                      },
                    ),
                    _BottomNavItem(
                      label: s.get('nav_profile'),
                      iconAsset: 'assets/icons/navigation-bar/profile.svg',
                      activeIconAsset:
                          'assets/icons/navigation-bar/identity-active.svg',
                      isActive: currentIndex == 3,
                      badgeCount: context
                          .watch<NotificationsBloc>()
                          .state
                          .unreadCount,
                      onTap: () {
                        _openTab(context, location, currentIndex == 3, '/profile');
                      },
                    ),
                    _BottomNavItem(
                      label: s.get('nav_cart'),
                      iconAsset: 'assets/icons/navigation-bar/cart.svg',
                      activeIconAsset:
                          'assets/icons/navigation-bar/shopping-active.svg',
                      isActive: currentIndex == 4,
                      badgeCount:
                          context.watch<CartBloc>().state.items.length,
                      onTap: () {
                        _openTab(context, location, currentIndex == 4, '/cart');
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomNavItem extends StatefulWidget {
  const _BottomNavItem({
    required this.label,
    required this.iconAsset,
    required this.isActive,
    required this.onTap,
    this.activeIconAsset,
    this.isPromotions = false,
    this.badgeCount = 0,
  });

  final String label;
  final String iconAsset;
  final String? activeIconAsset;
  final bool isActive;
  final VoidCallback onTap;
  final bool isPromotions;
  final int badgeCount;

  @override
  State<_BottomNavItem> createState() => _BottomNavItemState();
}

class _BottomNavItemState extends State<_BottomNavItem> {
  bool _isHovered = false;

  Widget _buildIcon(bool isPromotions) {
    const size = 22.0;

    if (widget.isActive && widget.activeIconAsset != null) {
      final activeAsset = widget.activeIconAsset!;
      if (activeAsset.endsWith('.png')) {
        return Image.asset(activeAsset, width: size, height: size);
      }
      return SvgPicture.asset(activeAsset, width: size, height: size);
    }

    return SvgPicture.asset(
      widget.iconAsset,
      width: size,
      height: size,
      colorFilter: isPromotions
          ? null
          : const ColorFilter.mode(AppColors.primary, BlendMode.srcIn),
    );
  }

  @override
  Widget build(BuildContext context) {
    final showSecondaryBg = widget.isActive || _isHovered;
    final isPromotions = widget.isPromotions;
    final colors = context.appColors;

    return SizedBox(
      width: widget.isPromotions ? 72.4 : 62,
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOut,
            padding: EdgeInsets.symmetric(
              vertical: isPromotions ? 6 : AppSpacing.sm,
              horizontal: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.md),
              color: isPromotions
                  ? null
                  : (showSecondaryBg ? colors.navActiveBackground : Colors.transparent),
              gradient: isPromotions ? AppColors.primaryGradient : null,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    _buildIcon(isPromotions),
                    if (widget.badgeCount > 0)
                      Positioned(
                        right: -4,
                        top: -4,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: AppColors.error,
                            shape: BoxShape.circle,
                          ),
                          constraints:
                              const BoxConstraints(minWidth: 14, minHeight: 14),
                          child: Text(
                            widget.badgeCount > 9 ? '9+' : '${widget.badgeCount}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 8,
                              fontWeight: FontWeight.w700,
                              height: 1,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                // Shrinks a long label ("Catégories") instead of cutting it.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    widget.label,
                    maxLines: 1,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 10,
                      fontWeight: isPromotions
                          ? FontWeight.w700
                          : (widget.isActive ? FontWeight.w600 : FontWeight.w400),
                      height: 1.1,
                      color: isPromotions
                          ? AppColors.textOnPrimary
                          : AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
