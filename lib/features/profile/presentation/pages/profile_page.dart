import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:my_madec/core/l10n/app_locale.dart';
import 'package:my_madec/core/l10n/l10n_extensions.dart';
import 'package:my_madec/core/l10n/locale_cubit.dart';
import 'package:my_madec/core/theme/app_colors.dart';
import 'package:my_madec/core/theme/app_theme_extension.dart';
import 'package:my_madec/core/theme/theme_cubit.dart';
import 'package:my_madec/core/l10n/price_format.dart';
import 'package:my_madec/core/services/cart_service.dart';
import 'package:my_madec/core/utils/bloc_refresh.dart';
import 'package:my_madec/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:my_madec/features/auth/presentation/bloc/auth_event.dart';
import 'package:my_madec/features/auth/presentation/bloc/auth_state.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  static const _bannerAsset = 'assets/images/Group 427319066.png';

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AuthBloc>().add(AuthUserRefreshRequested());
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final colors = context.appColors;

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            final user = state.user;
            final name = user?.fullName ?? s.get('profile_default_user');

            return RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () => refreshBloc(
                context.read<AuthBloc>(),
                () => context.read<AuthBloc>().add(AuthUserRefreshRequested()),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: _BackButton(
                      onPressed: () {
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.go('/home');
                        }
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Text(
                      s.get('profile_greeting', params: {'name': name}),
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 24,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w700,
                        height: 1.12,
                        letterSpacing: 0.10,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _ProfileBalanceBanner(
                      plafondMensuel: user?.plafondMensuel,
                    ),
                  ),
                  const SizedBox(height: 32),
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(20),
                        ),
                      ),
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 32, 16, 24),
                        children: [
                          _ProfileMenuItem(
                            title: s.get('profile_personal_info'),
                            iconAsset:
                                'assets/icons/navigation-bar/identity-card (2).svg',
                            onTap: () => context.push('/profile/info'),
                          ),
                          _ProfileMenuItem(
                            title: s.get('profile_orders'),
                            iconAsset: 'assets/icons/navigation-bar/transaction-history.svg',
                            onTap: () => context.push('/profile/orders'),
                          ),
                          _ProfileMenuItem(
                            title: s.get('profile_payment_methods'),
                            iconAsset: 'assets/icons/navigation-bar/credit-card-pos.svg',
                            onTap: () => context.push('/profile/cards'),
                          ),
                          BlocBuilder<ThemeCubit, ThemeMode>(
                            builder: (context, themeMode) {
                              final isDark = themeMode == ThemeMode.dark;
                              return _ProfileMenuItem(
                                title: s.get('profile_dark_mode'),
                                icon: isDark ? Icons.dark_mode : Icons.dark_mode_outlined,
                                trailing: _ProfileToggle(
                                  value: isDark,
                                  onChanged: (value) =>
                                      context.read<ThemeCubit>().setDarkMode(value),
                                ),
                                onTap: () => context.read<ThemeCubit>().toggle(),
                              );
                            },
                          ),
                          BlocBuilder<LocaleCubit, AppLocaleState>(
                            builder: (context, localeState) {
                              return _ProfileMenuItem(
                                title: s.get('profile_language'),
                                icon: Icons.language_outlined,
                                subtitle: AppLocale.label(localeState.locale),
                                onTap: () => _showLanguagePicker(context),
                              );
                            },
                          ),
                          _ProfileMenuItem(
                            title: s.get('profile_logout'),
                            iconAsset: 'assets/icons/navigation-bar/logout-circle-01.svg',
                            onTap: () {
                              context.read<AuthBloc>().add(AuthLogoutRequested());
                              context.go('/welcome');
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  void _showLanguagePicker(BuildContext context) {
    final s = context.s;
    final current = context.read<LocaleCubit>().state.locale.languageCode;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.appColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  s.get('profile_language'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: context.appColors.textPrimary,
                    fontSize: 16,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                _LanguageOption(
                  label: s.get('profile_language_fr'),
                  selected: current == 'fr',
                  onTap: () {
                    context.read<LocaleCubit>().setLocale(AppLocale.fr);
                    Navigator.pop(sheetContext);
                  },
                ),
                _LanguageOption(
                  label: s.get('profile_language_ar'),
                  selected: current == 'ar',
                  onTap: () {
                    context.read<LocaleCubit>().setLocale(AppLocale.ar);
                    Navigator.pop(sheetContext);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ProfileBalanceBanner extends StatelessWidget {
  const _ProfileBalanceBanner({this.plafondMensuel});

  final double? plafondMensuel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        CartService.instance.plafondRemainingNotifier,
        CartService.instance.plafondMensuelNotifier,
      ]),
      builder: (context, _) {
        final remaining = CartService.instance.plafondRemainingNotifier.value;
        final mensuel =
            CartService.instance.plafondMensuelNotifier.value ?? plafondMensuel;

        return ClipRRect(
          borderRadius: BorderRadius.circular(9),
          child: SizedBox(
            width: double.infinity,
            height: 193,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  ProfilePage._bannerAsset,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    color: AppColors.primary,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 130, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.s.get('profile_solde_actuel'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w500,
                          height: 22 / 14,
                        ),
                      ),
                      PriceFormat.text(
                        remaining != null
                            ? PriceFormat.dh(remaining, decimals: 0)
                            : '—',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w700,
                          height: 22 / 24,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        mensuel != null
                            ? '${context.s.get('plafond_monthly')} ${PriceFormat.dh(mensuel, decimals: 0)}'
                            : context.s.get('plafond_monthly'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w400,
                          height: 22 / 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
      icon: const Icon(Icons.arrow_back, size: 20),
    );
  }
}

class _ProfileMenuItem extends StatelessWidget {
  const _ProfileMenuItem({
    required this.title,
    required this.onTap,
    this.iconAsset,
    this.icon,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final String? iconAsset;
  final IconData? icon;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Row(
          children: [
            if (iconAsset != null)
              SvgPicture.asset(
                iconAsset!,
                width: 26,
                height: 26,
              )
            else
              Icon(
                icon,
                size: 26,
                color: AppColors.primary,
              ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 16,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: TextStyle(
                        color: colors.textMuted,
                        fontSize: 13,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null)
              trailing!
            else
              Icon(
                AppLocale.forwardChevron(context),
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}

class _ProfileToggle extends StatelessWidget {
  const _ProfileToggle({
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final background =
        value ? AppColors.primary : const Color(0xFFE2E8F0);

    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(40),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(40),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: Row(
            key: ValueKey(value),
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 16,
                height: 16,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: value ? Colors.transparent : Colors.white,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              const SizedBox(width: 2),
              SizedBox(
                width: 16,
                height: 16,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: value ? Colors.white : Colors.transparent,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguageOption extends StatelessWidget {
  const _LanguageOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
      title: Text(
        label,
        style: TextStyle(
          color: selected ? AppColors.primary : colors.textPrimary,
          fontSize: 16,
          fontFamily: 'Inter',
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
      trailing: selected
          ? const Icon(Icons.check_circle, color: AppColors.primary)
          : null,
    );
  }
}
