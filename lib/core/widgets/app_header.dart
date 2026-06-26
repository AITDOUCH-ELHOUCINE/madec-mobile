import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
    this.showNotifications = true,
  });

  final VoidCallback? onMenuPressed;
  final VoidCallback? onBackPressed;
  final VoidCallback? onSearchPressed;
  final VoidCallback? onNotificationsPressed;
  final bool showBackArrow;
  final bool showNotifications;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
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
                ),
                if (showBackArrow) ...[
                  const SizedBox(width: AppSpacing.sm),
                  _CircleIconButton(
                    icon: Icons.chevron_left,
                    onPressed: onBackPressed,
                  ),
                ],
              ],
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                child: Align(
                  alignment: Alignment.center,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: const _CartPill(),
                  ),
                ),
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (showNotifications) ...[
                  _NotificationButton(onPressed: onNotificationsPressed),
                  const SizedBox(width: AppSpacing.sm),
                ],
                _CircleIconButton(
                  icon: Icons.search,
                  onPressed: onSearchPressed,
                  backgroundColor: colors.iconButtonBackground,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({
    required this.icon,
    required this.onPressed,
    this.backgroundColor = AppColors.background,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final Color backgroundColor;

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
            child: Icon(icon, size: 20, color: AppColors.primary),
          ),
        ),
      ),
    );
  }
}

class _NotificationButton extends StatelessWidget {
  const _NotificationButton({this.onPressed});

  final VoidCallback? onPressed;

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
                color: colors.iconButtonBackground,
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
                      color: Color(0xFFE53935),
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
  const _CartPill();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        CartService.instance.totalNotifier,
        CartService.instance.plafondRemainingNotifier,
        CartService.instance.plafondMensuelNotifier,
      ]),
      builder: (context, _) {
        final total = CartService.instance.totalNotifier.value;
        final remaining = CartService.instance.plafondRemainingNotifier.value;
        final mensuel = CartService.instance.plafondMensuelNotifier.value;
        final blocked = CartService.instance.isPlafondBlocked;
        final exceeded = !blocked && remaining != null && total > remaining;

        if (blocked) {
          return PlafondSoldePill(
            remaining: remaining ?? 0,
            onTap: () => context.push('/cart'),
          );
        }

        return CartLimitPill(
          total: total,
          plafondMensuel: mensuel,
          exceeded: exceeded,
          onTap: () => context.push('/cart'),
        );
      },
    );
  }
}

