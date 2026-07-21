import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:my_madec/core/l10n/l10n_extensions.dart';
import 'package:my_madec/core/theme/app_colors.dart';
import 'package:my_madec/core/theme/app_spacing.dart';
import 'package:my_madec/core/theme/theme_cubit.dart';
import 'package:my_madec/core/theme/app_theme_extension.dart';
import 'package:my_madec/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:my_madec/features/auth/presentation/bloc/auth_event.dart';
import 'package:my_madec/features/auth/presentation/bloc/auth_state.dart';

class AppSideDrawer extends StatelessWidget {
  const AppSideDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final drawerWidth = MediaQuery.sizeOf(context).width * 0.9;
    final colors = context.appColors;

    return Drawer(
      width: drawerWidth,
      backgroundColor: colors.surface,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _DrawerHeader(),
            Divider(height: 1, color: colors.border),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                children: [
                  _DrawerItem(
                    iconAsset: 'assets/icons/navigation-bar/home.svg',
                    label: context.s.get('nav_home'),
                    onTap: () => _go(context, '/home'),
                  ),
                  _DrawerItem(
                    iconAsset: 'assets/icons/navigation-bar/categories.svg',
                    label: context.s.get('nav_categories'),
                    onTap: () => _go(context, '/catalogue'),
                  ),
                  _DrawerItem(
                    iconAsset: 'assets/icons/navigation-bar/promotions.svg',
                    label: context.s.get('nav_promotions'),
                    tintIcon: false,
                    onTap: () => _go(context, '/promotions'),
                  ),
                  _DrawerItem(
                    icon: Icons.local_offer_outlined,
                    label: context.s.get('nav_liquidations'),
                    onTap: () => _go(context, '/liquidations'),
                  ),
                  _DrawerItem(
                    icon: Icons.search,
                    label: context.s.get('nav_search'),
                    onTap: () => _go(context, '/search'),
                  ),
                  _DrawerItem(
                    iconAsset: 'assets/icons/navigation-bar/cart.svg',
                    label: context.s.get('nav_cart'),
                    onTap: () => _go(context, '/cart'),
                  ),
                  const Divider(indent: 16, endIndent: 16),
                  _DrawerItem(
                    icon: Icons.person_outline,
                    label: context.s.get('drawer_personal_info'),
                    onTap: () => _go(context, '/profile/info'),
                  ),
                  _DrawerItem(
                    icon: Icons.notifications_outlined,
                    label: context.s.get('notifications_title'),
                    onTap: () => _go(context, '/notifications'),
                  ),
                  _DrawerItem(
                    icon: Icons.receipt_long_outlined,
                    label: context.s.get('drawer_orders'),
                    onTap: () => _go(context, '/profile/orders'),
                  ),
                  _DrawerItem(
                    icon: Icons.credit_card_outlined,
                    label: context.s.get('drawer_payment'),
                    onTap: () => _go(context, '/profile/cards'),
                  ),
                  BlocBuilder<ThemeCubit, ThemeMode>(
                    builder: (context, themeMode) {
                      return _DrawerItem(
                        icon: themeMode == ThemeMode.dark
                            ? Icons.dark_mode
                            : Icons.dark_mode_outlined,
                        label: context.s.get('profile_dark_mode'),
                        trailing: Switch.adaptive(
                          value: themeMode == ThemeMode.dark,
                          onChanged: (v) =>
                              context.read<ThemeCubit>().setDarkMode(v),
                        ),
                        onTap: () => context.read<ThemeCubit>().toggle(),
                      );
                    },
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: colors.border),
            _DrawerItem(
              icon: Icons.logout,
              label: context.s.get('drawer_logout'),
              isDestructive: true,
              compact: true,
              onTap: () {
                Navigator.of(context).pop();
                context.read<AuthBloc>().add(AuthLogoutRequested());
                context.go('/welcome');
              },
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );
  }

  void _go(BuildContext context, String route) {
    Navigator.of(context).pop();
    context.go(route);
  }
}

class _DrawerHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final user = state.user;
        final name = user?.fullName ?? context.s.get('profile_default_user');
        final matricule = user?.matricule;
        final email = user?.email;
        final subtitle = (matricule != null && matricule.isNotEmpty)
            ? matricule
            : (email != null && email.isNotEmpty ? email : '');

        return Container(
          padding: const EdgeInsets.fromLTRB(20, 20, 12, 20),
          decoration: const BoxDecoration(
            color: Color(0xFF00578F),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Image.asset(
                      'assets/images/logo.png',
                      height: 40,
                      fit: BoxFit.contain,
                      alignment: Alignment.centerLeft,
                      color: Colors.white,
                      colorBlendMode: BlendMode.srcIn,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: Colors.white, size: 26),
                    tooltip: context.s.get('common_close'),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: 0.15),
                      shape: const CircleBorder(),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              CircleAvatar(
                radius: 28,
                backgroundColor: Colors.white.withValues(alpha: 0.2),
                child: Text(
                  name.isNotEmpty ? name[0].toUpperCase() : 'U',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Inter',
                ),
              ),
              if (subtitle.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 13,
                    fontFamily: 'Inter',
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.label,
    required this.onTap,
    this.iconAsset,
    this.icon,
    this.isDestructive = false,
    this.tintIcon = true,
    this.compact = false,
    this.trailing,
  });

  final String label;
  final VoidCallback onTap;
  final String? iconAsset;
  final IconData? icon;
  final bool isDestructive;
  final bool tintIcon;
  final bool compact;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final color = isDestructive ? AppColors.error : AppColors.primary;

    return ListTile(
      dense: compact,
      visualDensity: compact ? VisualDensity.compact : VisualDensity.standard,
      leading: iconAsset != null
          ? SvgPicture.asset(
              iconAsset!,
              width: compact ? 20 : 24,
              height: compact ? 20 : 24,
              colorFilter: tintIcon
                  ? ColorFilter.mode(color, BlendMode.srcIn)
                  : null,
            )
          : Icon(icon, color: color, size: compact ? 20 : 24),
      title: Text(
        label,
        style: TextStyle(
          color: isDestructive ? AppColors.error : AppColors.primary,
          fontSize: compact ? 14 : 16,
          fontWeight: FontWeight.w600,
          fontFamily: 'Inter',
          height: compact ? 1.2 : null,
        ),
      ),
      trailing: trailing,
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      contentPadding: EdgeInsets.symmetric(
        horizontal: 20,
        vertical: compact ? 0 : 2,
      ),
      minVerticalPadding: compact ? 0 : 4,
    );
  }
}
