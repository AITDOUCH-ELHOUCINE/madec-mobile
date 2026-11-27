import 'package:flutter/material.dart';
import 'package:my_madec/core/l10n/l10n_extensions.dart';
import 'package:my_madec/core/l10n/price_format.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:my_madec/features/auth/domain/entities/auth_user_entity.dart';
import 'package:my_madec/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:my_madec/features/auth/presentation/bloc/auth_event.dart';
import 'package:my_madec/features/auth/presentation/bloc/auth_state.dart';

class PersonalInfoPage extends StatefulWidget {
  const PersonalInfoPage({super.key});

  @override
  State<PersonalInfoPage> createState() => _PersonalInfoPageState();
}

class _PersonalInfoPageState extends State<PersonalInfoPage> {
  /// Hidden for now — fields stay in code for a future release.
  static const _showExtendedProfileFields = false;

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
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              color: Color(0xFFF8F8F8),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.arrow_back, color: Color(0xFF00578F), size: 20),
          ),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/profile');
            }
          },
        ),
        title: Text(
          context.s.get('profile_personal_info_title'),
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFF00578F),
            fontSize: 20,
            fontFamily: 'Inter',
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          final user = state.user;
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            child: Column(
              children: [
                _buildInfoItem(
                  svgPath: 'assets/icons/navigation-bar/user-circle-02.svg',
                  title: user?.fullName ?? 'Utilisateur',
                ),
                if (_showExtendedProfileFields) ...[
                  if (user?.matricule != null && user!.matricule!.isNotEmpty)
                    _buildInfoItem(
                      svgPath: 'assets/icons/navigation-bar/identity-card.svg',
                      title: user.matricule!,
                    ),
                  if (user?.email != null && user!.email!.isNotEmpty)
                    _buildInfoItem(
                      icon: Icons.email_outlined,
                      title: user.email!,
                    ),
                ],
                _buildInfoItem(
                  svgPath: 'assets/icons/navigation-bar/phone-check.svg',
                  title: _valueOrPlaceholder(user?.phone),
                ),
                if (_showExtendedProfileFields) ..._optionalInfoItems(user),
                _buildActionItem(
                  svgPath: 'assets/icons/navigation-bar/phone-check.svg',
                  title: context.s.get('profile_edit_phone'),
                  onTap: () => context.push('/profile/edit-phone'),
                ),
                _buildActionItem(
                  svgPath: 'assets/icons/navigation-bar/square-lock-password.svg',
                  title: context.s.get('profile_edit_password'),
                  onTap: () => context.push('/profile/change-password'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String _valueOrPlaceholder(String? value) {
    if (value == null || value.isEmpty) return 'Non renseigné';
    return value;
  }

  List<Widget> _optionalInfoItems(AuthUserEntity? user) {
    if (user == null) return [];

    final items = <Widget>[];

    void add(String label, String? value, {IconData? icon}) {
      if (value == null || value.isEmpty) return;
      items.add(
        _buildInfoItem(
          icon: icon ?? Icons.info_outline,
          title: '$label : $value',
        ),
      );
    }

    add(context.s.get('profile_company'), user.societe, icon: Icons.business_outlined);
    add(context.s.get('profile_agency'), user.agence, icon: Icons.store_outlined);
    if (user.plafondMensuel != null) {
      add(
        context.s.get('plafond_monthly'),
        PriceFormat.dh(user.plafondMensuel!, decimals: 0),
        icon: Icons.account_balance_wallet_outlined,
      );
    }

    return items;
  }

  Widget _buildInfoItem({
    String? svgPath,
    IconData? icon,
    required String title,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF1F1F1))),
      ),
      child: Row(
        children: [
          _buildLeadingIcon(svgPath: svgPath, icon: icon),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: Color(0xFF00578F),
                fontSize: 16,
                fontFamily: 'Inter',
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionItem({
    required String svgPath,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Color(0xFFF1F1F1))),
        ),
        child: Row(
          children: [
            _buildLeadingIcon(svgPath: svgPath),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF00578F),
                  fontSize: 16,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              color: Color(0xFF00578F),
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLeadingIcon({String? svgPath, IconData? icon}) {
    if (svgPath != null) {
      return SvgPicture.asset(
        svgPath,
        width: 24,
        height: 24,
      );
    }
    return Icon(
      icon ?? Icons.info_outline,
      color: const Color(0xFF00578F),
      size: 24,
    );
  }
}
