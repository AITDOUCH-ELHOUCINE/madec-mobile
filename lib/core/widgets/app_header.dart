import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:my_madec/core/theme/app_colors.dart';
import 'package:my_madec/core/theme/app_spacing.dart';
import 'package:my_madec/core/theme/app_theme_extension.dart';
import 'package:my_madec/core/services/cart_service.dart';
import 'package:my_madec/core/widgets/app_scaffold.dart';
import 'package:my_madec/core/widgets/cart_limit_pill.dart';
import 'package:my_madec/core/widgets/plafond_solde_pill.dart';
import 'package:my_madec/features/notifications/presentation/bloc/notifications_bloc.dart';
import 'package:my_madec/features/notifications/presentation/bloc/notifications_state.dart';

class AppHeader extends StatelessWidget implements PreferredSizeWidget {
  const AppHeader({
    super.key,
    this.onMenuPressed,
    this.onBackPressed,
    this.onSearchPressed,
    this.onNotificationsPressed,
    this.showBackArrow = true,
    this.showNotifications = false,
  });

  final VoidCallback? onMenuPressed;
  final VoidCallback? onBackPressed;
  final VoidCallback? onSearchPressed;
  final VoidCallback? onNotificationsPressed;
  final bool showBackArrow;
  final bool showNotifications;

  @override
  Size get preferredSize => const Size.fromHeight(68);

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return ListenableBuilder(
      listenable: Listenable.merge([
        CartService.instance.plafondRemainingNotifier,
        CartService.instance.plafondMensuelNotifier,
      ]),
      builder: (context, _) {
        final remaining = CartService.instance.plafondRemainingNotifier.value;
        final blocked = remaining != null && remaining <= 0;
        final iconBg =
            blocked ? AppColors.secondary : colors.iconButtonBackground;

        return SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: Row(
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _CircleIconButton(
                      icon: Icons.menu,
                      onPressed: onMenuPressed ?? AppScaffold.openDrawer,
                      backgroundColor: iconBg,
                    ),
                    if (showBackArrow) ...[
                      const SizedBox(width: AppSpacing.sm),
                      _CircleIconButton(
                        svgAsset:
                            'assets/icons/navigation-bar/Group 427319032.svg',
                        onPressed: onBackPressed,
                        backgroundColor: iconBg,
                        iconSize: 10,
                        svgHeight: 16,
                      ),
                    ],
                  ],
                ),
                Expanded(
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                    child: _CartPill(
                      alignment: !showBackArrow && !showNotifications
                          ? Alignment.centerRight
                          : Alignment.center,
                    ),
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (showNotifications) ...[
                      _NotificationButton(
                        onPressed: onNotificationsPressed,
                        backgroundColor: iconBg,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                    ],
                    _CircleIconButton(
                      icon: Icons.search,
                      onPressed: onSearchPressed,
                      backgroundColor: iconBg,
                      iconSize: 14,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({
    this.icon,
    this.svgAsset,
    required this.onPressed,
    this.backgroundColor = AppColors.background,
    this.iconSize = 20,
    this.svgHeight,
  }) : assert(icon != null || svgAsset != null);

  final IconData? icon;
  final String? svgAsset;
  final VoidCallback? onPressed;
  final Color backgroundColor;
  final double iconSize;
  final double? svgHeight;

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor == AppColors.background
        ? context.appColors.iconButtonBackground
        : backgroundColor;
    return SizedBox(
      width: 36,
      height: 36,
      child: Material(
        color: bg,
        shape: const StadiumBorder(),
        child: InkWell(
          onTap: onPressed,
          customBorder: const StadiumBorder(),
          child: Center(
            child: svgAsset != null
                ? SvgPicture.asset(
                    svgAsset!,
                    width: iconSize,
                    height: svgHeight,
                  )
                : Icon(icon, size: iconSize, color: AppColors.primary),
          ),
        ),
      ),
    );
  }
}

class _NotificationButton extends StatelessWidget {
  const _NotificationButton({this.onPressed, this.backgroundColor});

  final VoidCallback? onPressed;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NotificationsBloc, NotificationsState>(
      builder: (context, state) {
        final count = state.unreadCount;
        final colors = context.appColors;
        return SizedBox(
          width: 36,
          height: 36,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Material(
                color: backgroundColor ?? colors.iconButtonBackground,
                shape: const StadiumBorder(),
                child: InkWell(
                  onTap: onPressed ?? () => context.push('/notifications'),
                  customBorder: const StadiumBorder(),
                  child: const Center(
                    child: Icon(
                      Icons.notifications_outlined,
                      size: 20,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
              if (count > 0)
                Positioned(
                  right: -2,
                  top: -2,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: AppColors.error,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                    child: Text(
                      count > 9 ? '9+' : '$count',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        height: 1,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _CartPill extends StatelessWidget {
  const _CartPill({this.alignment = Alignment.center});

  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        CartService.instance.totalNotifier,
        CartService.instance.plafondSpentNotifier,
        CartService.instance.plafondRemainingNotifier,
        CartService.instance.plafondMensuelNotifier,
      ]),
      builder: (context, _) {
        final cartTotal = CartService.instance.totalNotifier.value;
        final spent = CartService.instance.plafondSpentNotifier.value;
        final remaining =
            CartService.instance.plafondRemainingNotifier.value;
        final mensuel = CartService.instance.plafondMensuelNotifier.value;
        // Solde = remaining; fall back to mensuel only before first sync.
        final solde = remaining ?? mensuel;
        final blocked = remaining != null && remaining <= 0;
        // Red warning if current cart would exceed remaining solde.
        final exceeded = !blocked && solde != null && cartTotal > solde;

        if (blocked) {
          return Align(
            alignment: alignment,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: PlafondSoldePill(
                remaining: remaining,
                onTap: () => context.push('/cart'),
              ),
            ),
          );
        }

        return Align(
          alignment: alignment,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: CartLimitPill(
              spent: spent,
              remaining: solde,
              exceeded: exceeded,
              onTap: () => context.push('/cart'),
            ),
          ),
        );
      },
    );
  }
}

